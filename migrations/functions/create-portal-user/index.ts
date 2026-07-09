import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type CreatePortalUserPayload = {
  phone: string;
  pin: string;
  institution_id: string;
  role: "teacher" | "parent";
  display_name?: string;
  ref_type: "staff" | "student";
  ref_id: string;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  const authHeader = req.headers.get("Authorization") || "";
  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const adminClient = createClient(supabaseUrl, serviceRoleKey);

  const { data: authData, error: authError } = await userClient.auth.getUser();
  if (authError || !authData.user) {
    return json({ error: "You must be signed in." }, 401);
  }

  const payload = await req.json() as CreatePortalUserPayload;
  const { phone, pin, institution_id, role, display_name, ref_type, ref_id } = payload;

  if (!phone || !pin || !institution_id || !role || !ref_type || !ref_id) {
    return json({ error: "Missing required field", missing: { phone: !phone, pin: !pin, institution_id: !institution_id, role: !role, ref_type: !ref_type, ref_id: !ref_id } }, 400);
  }
  if (pin.length < 4) {
    return json({ error: "PIN must be at least 4 characters." }, 400);
  }

  // Normalize phone to E.164 format
  const normalizedPhone = normalizePhone(phone);
  if (!normalizedPhone) {
    return json({ error: "Invalid phone number format." }, 400);
  }

  // Derive a stable email from phone (Supabase Auth's signInWithPassword supports email+password)
  // Format: p{digits}@{institution_id}.portal
  const phoneDigits = normalizedPhone.replace(/\D/g, '');
  const portalEmail = `p${phoneDigits}@${institution_id.slice(0, 8)}.portal`;

  // Verify caller is member of this institution
  const { data: membership, error: membershipError } = await adminClient
    .from("institution_members")
    .select("role")
    .eq("user_id", authData.user.id)
    .eq("institution_id", institution_id)
    .maybeSingle();

  if (membershipError || !membership) {
    return json({ error: "You are not a member of this institution." }, 403);
  }

  // Check if a portal user already exists for this phone + institution
  const { data: existingPortal } = await adminClient
    .from("portal_users")
    .select("auth_user_id, display_name")
    .eq("institution_id", institution_id)
    .eq("phone", normalizedPhone)
    .maybeSingle();

  if (existingPortal?.auth_user_id) {
    // Try to add email to the existing Auth user (might be phone-only from old sync)
    const { error: updateError } = await adminClient.auth.admin.updateUserById(
      existingPortal.auth_user_id,
      { email: portalEmail, email_confirm: true }
    );
    if (!updateError) {
      return json({ auth_user_id: existingPortal.auth_user_id, created: false, email: portalEmail });
    }
    // Update failed — delete old Auth user + portal_users record, will recreate below
    console.warn("[create-portal-user] updating existing user, deleting and recreating:", updateError.message);
    await adminClient.auth.admin.deleteUser(existingPortal.auth_user_id).catch(() => {});
    await adminClient.from("portal_users").delete().eq("auth_user_id", existingPortal.auth_user_id).catch(() => {});
  }

  // Check if an Auth user with this email already exists
  const { data: existingUsers } = await adminClient.auth.admin.listUsers();
  const existingUser = existingUsers?.users?.find((u) => u.email === portalEmail);

  let authUserId: string;

  if (existingUser) {
    authUserId = existingUser.id;
  } else {
    // Create new Supabase Auth user with email
    const { data: newUser, error: createError } = await adminClient.auth.admin.createUser({
      email: portalEmail,
      password: pin,
      email_confirm: true,
      user_metadata: {
        display_name: display_name || phone,
        institution_id,
        phone: normalizedPhone,
        role,
        ref_type,
        ref_id,
      },
    });

    if (createError || !newUser.user) {
      return json({ error: createError?.message || "Could not create portal user." }, 400);
    }
    authUserId = newUser.user.id;
  }

  // Upsert into portal_users
  const { error: portalError } = await adminClient.from("portal_users").upsert({
    institution_id,
    phone: normalizedPhone,
    role,
    display_name: display_name || null,
    auth_user_id: authUserId,
  }, { onConflict: "phone,institution_id" });

  if (portalError) {
    if (!existingUser) {
      await adminClient.auth.admin.deleteUser(authUserId);
    }
    return json({ error: portalError.message }, 400);
  }

  return json({ auth_user_id: authUserId, created: !existingUser, email: portalEmail });
});

function normalizePhone(phone: string): string | null {
  const p = phone.trim();
  if (p.startsWith("+")) return p;
  if (/^0[2345]\d{8}$/.test(p)) return "+233" + p.slice(1);
  if (/^233\d{9}$/.test(p)) return "+" + p;
  if (/^\d+$/.test(p)) return "+" + p;
  return null;
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
