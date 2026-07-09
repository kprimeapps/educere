import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type ProvisionPayload = {
  name: string;
  slug: string;
  plan?: string;
  status?: string;
  admin_name: string;
  admin_email: string;
  admin_password: string;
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
    return json({ error: "You must be signed in as a platform admin." }, 401);
  }

  const { data: platformAdmin } = await adminClient
    .from("platform_admins")
    .select("user_id")
    .eq("user_id", authData.user.id)
    .maybeSingle();

  if (!platformAdmin) {
    return json({ error: "Only platform admins can provision institutions." }, 403);
  }

  const payload = await req.json() as ProvisionPayload;
  const slug = cleanSlug(payload.slug || payload.name);
  if (!payload.name || !slug || !payload.admin_email || !payload.admin_password) {
    return json({ error: "Institution name, slug, admin email, and password are required." }, 400);
  }

  const { data: institution, error: institutionError } = await adminClient
    .from("institutions")
    .insert({
      name: payload.name,
      slug,
      plan: payload.plan || "starter",
      status: payload.status || "active",
    })
    .select("*")
    .single();
  if (institutionError) return json({ error: institutionError.message }, 400);

  const { data: userData, error: userError } = await adminClient.auth.admin.createUser({
    email: payload.admin_email,
    password: payload.admin_password,
    email_confirm: true,
    user_metadata: {
      display_name: payload.admin_name,
      institution_id: institution.id,
      institution_slug: institution.slug,
      role: "admin",
    },
  });
  if (userError || !userData.user) {
    await adminClient.from("institutions").delete().eq("id", institution.id);
    return json({ error: userError?.message || "Could not create admin user." }, 400);
  }

  const defaultRoles = [
    { name: "academic", access: ["overview", "academics"] },
    { name: "hr", access: ["overview", "hr"] },
    { name: "finance", access: ["overview", "finance"] },
    { name: "reports", access: ["overview", "reports"] },
    { name: "admin", access: ["hr", "finance", "auxiliary", "admin"] },
    { name: "superadmin", access: ["overview", "academics", "hr", "finance", "auxiliary", "reports", "admin"] },
  ];

  await adminClient.from("institution_roles").insert(
    defaultRoles.map((role) => ({
      institution_id: institution.id,
      name: role.name,
      access: role.access,
    })),
  );

  await adminClient.from("institution_members").insert({
    institution_id: institution.id,
    user_id: userData.user.id,
    role: "admin",
    display_name: payload.admin_name || "Institution Admin",
  });

  await adminClient.from("provisioning_audit").insert({
    actor_user_id: authData.user.id,
    institution_id: institution.id,
    action: "institution.provisioned",
    details: { admin_email: payload.admin_email, slug: institution.slug, plan: institution.plan },
  });

  return json({
    institution,
    admin_user: { id: userData.user.id, email: userData.user.email },
  });
});

function cleanSlug(value: string) {
  return value.toLowerCase().trim().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
