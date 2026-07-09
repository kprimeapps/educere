import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type AddMemberPayload = {
  institution_id: string;
  display_name: string;
  email: string;
  password: string;
  role: string;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return json("ok", 200);
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const supabaseUrl    = Deno.env.get("SUPABASE_URL")!;
  const anonKey        = Deno.env.get("SUPABASE_ANON_KEY")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  // Verify the caller has a valid session
  const authHeader = req.headers.get("Authorization") || "";
  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const adminClient = createClient(supabaseUrl, serviceRoleKey);

  const { data: authData, error: authError } = await userClient.auth.getUser();
  if (authError || !authData.user) {
    return json({ error: "You must be signed in to add members." }, 401);
  }

  // Parse and validate payload
  const payload = await req.json() as AddMemberPayload;
  const { institution_id, display_name, email, password, role } = payload;

  if (!institution_id || !email || !password || !role) {
    return json({ error: "institution_id, email, password, and role are required." }, 400);
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return json({ error: "Invalid email address." }, 400);
  }
  if (password.length < 8) {
    return json({ error: "Password must be at least 8 characters." }, 400);
  }

  // Verify the caller is an admin or superadmin of this institution
  const { data: callerMembership, error: membershipError } = await adminClient
    .from("institution_members")
    .select("role")
    .eq("user_id", authData.user.id)
    .eq("institution_id", institution_id)
    .maybeSingle();

  if (membershipError || !callerMembership) {
    return json({ error: "You are not a member of this institution." }, 403);
  }
  if (!["admin", "superadmin"].includes(callerMembership.role)) {
    return json({ error: "Only institution admins can add members." }, 403);
  }

  // Verify the institution exists and is active
  const { data: institution, error: institutionError } = await adminClient
    .from("institutions")
    .select("id,name,slug,status")
    .eq("id", institution_id)
    .maybeSingle();

  if (institutionError || !institution) {
    return json({ error: "Institution not found." }, 404);
  }
  if (institution.status === "suspended") {
    return json({ error: "This institution workspace is suspended." }, 403);
  }

  // Verify the role exists for this institution
  const { data: roleRecord } = await adminClient
    .from("institution_roles")
    .select("name")
    .eq("institution_id", institution_id)
    .eq("name", role)
    .maybeSingle();

  if (!roleRecord) {
    return json({ error: `Role "${role}" does not exist in this institution.` }, 400);
  }

  // Check if a user with this email already exists in Auth
  const { data: existingUsers } = await adminClient.auth.admin.listUsers();
  const existingUser = existingUsers?.users?.find((u) => u.email === email);

  let userId: string;

  if (existingUser) {
    // User exists in Auth — check if they're already a member of this institution
    const { data: existingMembership } = await adminClient
      .from("institution_members")
      .select("id")
      .eq("user_id", existingUser.id)
      .eq("institution_id", institution_id)
      .maybeSingle();

    if (existingMembership) {
      return json({ error: "A member with this email already exists in this workspace." }, 409);
    }
    userId = existingUser.id;
  } else {
    // Create new Auth user
    const { data: newUser, error: createError } = await adminClient.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: {
        display_name: display_name || email,
        institution_id,
        institution_slug: institution.slug,
        role,
      },
    });

    if (createError || !newUser.user) {
      return json({ error: createError?.message || "Could not create user account." }, 400);
    }
    userId = newUser.user.id;
  }

  // Insert institution_members row
  const { error: memberError } = await adminClient
    .from("institution_members")
    .insert({
      institution_id,
      user_id:      userId,
      role,
      display_name: display_name || email,
    });

  if (memberError) {
    return json({ error: memberError.message }, 400);
  }

  // Audit log
  await adminClient.from("provisioning_audit").insert({
    actor_user_id:  authData.user.id,
    institution_id,
    action:         "member.added",
    details: {
      new_user_email: email,
      new_user_id:    userId,
      role,
    },
  });

  return json({
    user_id: userId,
    email,
    message: `${display_name || email} added to ${institution.name} as ${role}.`,
  });
});

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
