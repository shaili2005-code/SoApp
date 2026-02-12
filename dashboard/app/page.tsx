"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";
import Cookies from "js-cookie";
import { jwtDecode } from "jwt-decode"; // Correct import for named export

export default function Home() {
  const router = useRouter();

  useEffect(() => {
    const token = Cookies.get("token");

    if (!token) {
      router.push("/login");
      return;
    }

    try {
      const decoded: any = jwtDecode(token);
      const role = decoded.role;

      if (role === "admin") {
        router.push("/admin");
      } else if (role === "store") {
        router.push("/store");
      } else {
        // Customers shouldn't be here
        Cookies.remove("token");
        router.push("/login?error=mobile_only");
      }
    } catch (error) {
      console.error("Token decode error:", error);
      Cookies.remove("token");
      router.push("/login");
    }
  }, [router]);

  return (
    <div className="flex min-h-screen items-center justify-center bg-gray-100">
      <div className="flex flex-col items-center gap-4">
        <div className="h-12 w-12 animate-spin rounded-full border-4 border-blue-600 border-t-transparent"></div>
        <p className="text-gray-600 font-medium">Redirecting to your dashboard...</p>
      </div>
    </div>
  );
}
