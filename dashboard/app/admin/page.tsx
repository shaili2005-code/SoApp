'use client';

export default function AdminDashboard() {
    return (
        <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">Store Approvals</h3>
                <p className="text-sm text-gray-500 mt-1">Review pending store registrations</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Pending &rarr;</button>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">User Management</h3>
                <p className="text-sm text-gray-500 mt-1">Manage all system users</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Users &rarr;</button>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">System Logs</h3>
                <p className="text-sm text-gray-500 mt-1">Monitor system activity</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Logs &rarr;</button>
            </div>
        </div>
    );
}
