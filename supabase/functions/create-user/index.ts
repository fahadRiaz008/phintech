// Phintech LMS — create-user Edge Function
//
// Lets an ADMIN create a login account (teacher or student) from the
// Admin panel, together with the teachers/students record. Creating
// users for other people requires the service-role key, which must
// never ship inside the app — that is why this runs as an Edge
// Function. SUPABASE_URL / SUPABASE_ANON_KEY /
// SUPABASE_SERVICE_ROLE_KEY are provided automatically by Supabase.
//
// Deploy: Supabase Dashboard -> Edge Functions -> Create function,
// name it exactly "create-user", paste this file, Deploy.
// Keep "Verify JWT" ON (the default).

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// The Flutter web app calls this from the browser, so every
// response needs CORS headers and the preflight OPTIONS request
// must be answered — without them the browser blocks the call
// and the app only sees "status 0".
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...corsHeaders },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  try {
    const authHeader = req.headers.get("Authorization") ?? "";
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    // Who is calling?
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
      error: userError,
    } = await userClient.auth.getUser();
    if (userError || !user) {
      return json({ error: "Not signed in" }, 401);
    }

    const admin = createClient(supabaseUrl, serviceKey);

    // Only admins may create accounts.
    const { data: profile } = await admin
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .single();
    if (profile?.role !== "admin") {
      return json({ error: "Only admin can create accounts" }, 403);
    }

    const body = await req.json();
    const { email, password, full_name, role, details } = body ?? {};
    if (!email || !password || !["teacher", "student"].includes(role)) {
      return json(
        { error: "email, password and a valid role are required" },
        400,
      );
    }

    // Create the login. The handle_new_user trigger creates the
    // profiles row from this metadata.
    const { data: created, error: createError } =
      await admin.auth.admin.createUser({
        email,
        password,
        email_confirm: true,
        user_metadata: { full_name: full_name ?? "", role },
        // Only the service role can set app_metadata, so the
        // handle_new_user trigger uses this stamp to tell an
        // Admin-created account apart from a public signup
        // (whose requested role is never trusted).
        app_metadata: { created_by_admin: true },
      });
    if (createError) {
      return json({ error: createError.message }, 400);
    }
    const newId = created.user.id;

    // Set the profile role directly with the service role. The
    // signup trigger defaults public signups to "student" and
    // only trusts Admin-created accounts; writing the role here
    // as well makes the result certain either way.
    const { error: profileError } = await admin.from("profiles").upsert(
      {
        id: newId,
        full_name: full_name ?? "",
        email,
        role,
      },
      { onConflict: "id" },
    );
    if (profileError) {
      return json({ error: profileError.message }, 400);
    }

    // Attach the role record (teachers / students row).
    if (role === "teacher") {
      const { error } = await admin.from("teachers").upsert(
        { profile_id: newId, ...(details ?? {}) },
        { onConflict: "profile_id" },
      );
      if (error) return json({ error: error.message }, 400);
    } else {
      const { error } = await admin.from("students").upsert(
        { profile_id: newId, ...(details ?? {}) },
        { onConflict: "profile_id" },
      );
      if (error) return json({ error: error.message }, 400);
    }

    return json({ id: newId }, 200);
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
