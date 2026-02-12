'use client';

export default function StoreDashboard() {
    return (
        <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">Products</h3>
                <p className="text-sm text-gray-500 mt-1">Manage your inventory</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Products &rarr;</button>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">Orders</h3>
                <p className="text-sm text-gray-500 mt-1">Track customer orders</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Orders &rarr;</button>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm border border-gray-100">
                <h3 className="font-semibold text-gray-900">Analytics</h3>
                <p className="text-sm text-gray-500 mt-1">Sales performance</p>
                <button className="mt-4 text-sm font-medium text-indigo-600 hover:text-indigo-700">View Reports &rarr;</button>
            </div>
        </div>
    );
}
