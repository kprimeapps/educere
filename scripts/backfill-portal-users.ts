#!/usr/bin/env node
/**
 * Backfill portal users — creates Supabase Auth accounts for existing
 * teaching staff and parent guardians who don't have one yet.
 *
 * Usage:
 *   SUPABASE_URL=https://nqdvuiusryperaewdkga.supabase.co \
 *   SERVICE_ROLE_KEY=eyJ... \
 *   INSTITUTION_ID=<uuid> \
 *   node scripts/backfill-portal-users.mjs
 *
 * To get your service_role key:
 *   supabase secrets list | grep SERVICE_ROLE_KEY
 */

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL");
const SERVICE_ROLE_KEY = Deno.env.get("SERVICE_ROLE_KEY");
const INSTITUTION_ID = Deno.env.get("INSTITUTION_ID");

if (!SUPABASE_URL || !SERVICE_ROLE_KEY || !INSTITUTION_ID) {
  console.error("Missing SUPABASE_URL, SERVICE_ROLE_KEY, or INSTITUTION_ID");
  Deno.exit(1);
}

const admin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY);
const stats = { attempted: 0, created: 0, skipped: 0, errors: 0 };
const synced = new Set();

async function createPortal(phone, pin, role, displayName, refType, refId) {
  const key = `${INSTITUTION_ID}:${phone}`;
  if (synced.has(key)) return;
  synced.add(key);
  stats.attempted++;

  // Check portal_users
  const { data: existing } = await admin
    .from("portal_users")
    .select("auth_user_id")
    .eq("institution_id", INSTITUTION_ID)
    .eq("phone", phone)
    .maybeSingle();
  if (existing?.auth_user_id) { stats.skipped++; return; }

  // Check existing Auth user by phone
  const { data: users } = await admin.auth.admin.listUsers();
  const found = users?.users?.find((u) => u.phone === phone);
  let authUserId;

  if (found) {
    authUserId = found.id;
  } else {
    const { data: nu, error: ce } = await admin.auth.admin.createUser({
      phone,
      password: pin,
      phone_confirm: true,
      user_metadata: { display_name: displayName, institution_id: INSTITUTION_ID, role, ref_type: refType, ref_id: refId },
    });
    if (ce || !nu?.user) { console.error(`  ✗ ${phone}: ${ce?.message}`); stats.errors++; return; }
    authUserId = nu.user.id;
  }

  const { error: pe } = await admin.from("portal_users").insert({
    institution_id: INSTITUTION_ID, phone, role, display_name: displayName, auth_user_id: authUserId,
  });
  if (pe) { console.error(`  ✗ portal_users insert: ${pe.message}`); stats.errors++; return; }
  stats.created++;
  console.log(`  ✓ ${phone} (${role}) — ${found ? "existing auth" : "new auth"}`);
}

// ── Teaching staff ──
console.log("\n📋 Backfilling portal users…\n");

const { data: staff } = await admin.from("staff").select("staff_no,type,fname,lname,phone,pin").eq("institution_id", INSTITUTION_ID);
if (staff) {
  for (const s of staff) {
    if (s.type !== "teaching" || !s.phone || !s.pin) continue;
    await createPortal(s.phone, s.pin, "teacher", `${s.fname} ${s.lname}`, "staff", s.staff_no);
  }
}

// ── Parent guardians ──
const { data: students } = await admin.from("students").select("student_no,full_name,guardian_name,guardian_phone,pin").eq("institution_id", INSTITUTION_ID);
if (students) {
  for (const s of students) {
    if (!s.guardian_phone || !s.pin) continue;
    await createPortal(s.guardian_phone, s.pin, "parent", s.guardian_name || s.full_name, "student", s.student_no);
  }
}

// ── Summary ──
console.log(`\nDone — ${stats.attempted} attempted, ${stats.created} created, ${stats.skipped} skipped, ${stats.errors} errors\n`);
