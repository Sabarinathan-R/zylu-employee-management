<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Infrastructure\Persistence\Eloquent\Models\EmployeeModel;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $today = CarbonImmutable::today();

        // First 10 records explicitly cover every tenure & status boundary condition.
        $boundaryEmployees = [
            [
                'employee_code' => 'ZYL-1001',
                'full_name' => 'Aarav Gowda',
                'email' => 'aarav.gowda@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Principal Architect',
                'joined_at' => $today->subYears(7)->subMonths(4)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1002',
                'full_name' => 'Divya Hegde',
                'email' => 'divya.hegde@zylu.co',
                'department' => 'Platform',
                'designation' => 'Staff SRE Engineer',
                'joined_at' => $today->subYears(6)->subMonths(1)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1003',
                'full_name' => 'Karthik Shetty',
                'email' => 'karthik.shetty@zylu.co',
                'department' => 'Mobile',
                'designation' => 'Lead Flutter Engineer',
                'joined_at' => $today->subYears(5)->subDay()->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1004',
                'full_name' => 'Priya Murthy',
                'email' => 'priya.murthy@zylu.co',
                'department' => 'Product',
                'designation' => 'Senior Product Manager',
                'joined_at' => $today->subYears(5)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1005',
                'full_name' => 'Rohan Kulkarni',
                'email' => 'rohan.kulkarni@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Backend Specialist',
                'joined_at' => $today->subYears(8)->subMonths(2)->format('Y-m-d'),
                'status' => 'inactive',
            ],
            [
                'employee_code' => 'ZYL-1006',
                'full_name' => 'Ananya Deshpande',
                'email' => 'ananya.deshpande@zylu.co',
                'department' => 'Design',
                'designation' => 'Design Systems Lead',
                'joined_at' => $today->subYears(5)->subMonths(6)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1007',
                'full_name' => 'Vikram Rao',
                'email' => 'vikram.rao@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Senior PHP Engineer',
                'joined_at' => $today->subYears(3)->subMonths(3)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1008',
                'full_name' => 'Sneha Nair',
                'email' => 'sneha.nair@zylu.co',
                'department' => 'People Ops',
                'designation' => 'People Partner',
                'joined_at' => $today->subYears(1)->subMonths(7)->format('Y-m-d'),
                'status' => 'active',
            ],
            [
                'employee_code' => 'ZYL-1009',
                'full_name' => 'Manjunath Kamath',
                'email' => 'manjunath.kamath@zylu.co',
                'department' => 'QA',
                'designation' => 'Automation Engineer',
                'joined_at' => $today->subYears(2)->subMonths(5)->format('Y-m-d'),
                'status' => 'inactive',
            ],
            [
                'employee_code' => 'ZYL-1010',
                'full_name' => 'Keerthana Urs',
                'email' => 'keerthana.urs@zylu.co',
                'department' => 'AI Systems',
                'designation' => 'ML Engineer',
                'joined_at' => $today->subMonths(5)->format('Y-m-d'),
                'status' => 'active',
            ],
        ];

        $firstNames = [
            'Siddharth', 'Meera', 'Prajwal', 'Deepika', 'Nikhil',
            'Kavya', 'Arjun', 'Shreya', 'Pranav', 'Pooja',
            'Varun', 'Rashmi', 'Harish', 'Nithya', 'Tejaswini',
            'Adithya', 'Bhavana', 'Chetan', 'Darshan', 'Eshwari',
            'Gaurav', 'Hemalatha', 'Ishaan', 'Janavi', 'Kiran',
            'Lakshmi', 'Madhav', 'Nandini', 'Omkar', 'Pallavi',
        ];

        $lastNames = [
            'Bhat', 'Pai', 'Shenoy', 'Acharya', 'Krishnan',
            'Prabhu', 'Nayak', 'Menon', 'Iyer', 'Subramanian',
            'Rajagopal', 'Bharadwaj', 'Keshav', 'Venkatesh', 'Patil',
            'Shastry', 'Upadhyaya', 'Choudhary', 'Nagaraj', 'Srinivas',
            'Narayan', 'Balaji', 'Raghavan', 'Sundaram', 'Joshi',
        ];

        $departments = [
            'Engineering' => ['Staff Engineer', 'Senior Backend Engineer', 'Full-Stack Engineer', 'Tech Lead'],
            'Platform' => ['Cloud Architect', 'DevOps Engineer', 'Platform Engineer', 'SRE Specialist'],
            'Mobile' => ['Flutter Engineer', 'iOS Engineer', 'Android Engineer', 'Mobile Lead'],
            'Product' => ['Product Manager', 'Associate PM', 'Product Analyst', 'Group PM'],
            'Design' => ['UI/UX Designer', 'Product Designer', 'Visual Designer', 'UX Researcher'],
            'AI Systems' => ['ML Engineer', 'Applied Scientist', 'Data Engineer', 'AI Architect'],
            'QA' => ['SDET', 'QA Lead', 'Performance Tester', 'Automation Analyst'],
            'People Ops' => ['HR Business Partner', 'Talent Specialist', 'Workplace Ops', 'L&D Lead'],
        ];
        $deptKeys = array_keys($departments);

        $usedNames = array_fill_keys(array_column($boundaryEmployees, 'full_name'), true);
        $records = $boundaryEmployees;
        $seq = 11;

        for ($i = 0; count($records) < 150; $i++) {
            $first = $firstNames[$i % count($firstNames)];
            $lastIndex = ((int) floor($i / count($firstNames)) + ($i * 3)) % count($lastNames);
            $last = $lastNames[$lastIndex];
            $fullName = "{$first} {$last}";

            if (isset($usedNames[$fullName])) {
                continue;
            }
            $usedNames[$fullName] = true;

            $dept = $deptKeys[$seq % count($deptKeys)];
            $roles = $departments[$dept];
            $designation = $roles[$seq % count($roles)];

            $isInactive = ($seq % 10) === 0;
            $isLongTenure = ($seq % 3) === 0;

            $joinedAt = $isLongTenure
                ? $today->subYears(5 + ($seq % 4))->subMonths(($seq % 10) + 1)
                : $today->subYears($seq % 4)->subMonths(($seq % 10) + 1);

            $slug = strtolower("{$first}.{$last}");
            $records[] = [
                'employee_code' => sprintf('ZYL-%04d', 1000 + $seq),
                'full_name' => $fullName,
                'email' => "{$slug}@zylu.co",
                'department' => $dept,
                'designation' => $designation,
                'joined_at' => $joinedAt->format('Y-m-d'),
                'status' => $isInactive ? 'inactive' : 'active',
            ];
            $seq++;
        }

        EmployeeModel::query()->upsert(
            $records,
            ['employee_code'],
            ['full_name', 'email', 'department', 'designation', 'joined_at', 'status'],
        );
    }
}
