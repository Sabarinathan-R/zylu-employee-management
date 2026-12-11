import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/employee.dart';
import '../bloc/employee_list_cubit.dart';
import '../bloc/employee_list_state.dart';
import '../widgets/app_sidebar.dart';
import '../widgets/delete_employee_dialog.dart';
import '../widgets/departments_overview_view.dart';
import '../widgets/employee_directory_states.dart';
import '../widgets/employee_filter_toolbar.dart';
import '../widgets/employee_form_sheet.dart';
import '../widgets/employee_pagination_bar.dart';
import '../widgets/employee_stats_bar.dart';
import '../widgets/high_experienced_banner.dart';
import '../widgets/mobile_top_bar.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<EmployeeListCubit>().setSearchQuery(value);
      }
    });
  }

  Future<void> _openCreateDialog() async {
    final cubit = context.read<EmployeeListCubit>();
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => EmployeeFormDialog(
        departments: cubit.state.stats.departments,
        onSubmit: cubit.addEmployee,
        onFetchNextCode: cubit.fetchNextEmployeeCode,
        onCheckEmailAvailable: cubit.checkEmailAvailable,
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee created successfully.')),
      );
    }
  }

  Future<void> _openEditDialog(Employee employee) async {
    final cubit = context.read<EmployeeListCubit>();
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => EmployeeFormDialog(
        initialEmployee: employee,
        departments: cubit.state.stats.departments,
        onSubmit: (input) => cubit.editEmployee(employee.id, input),
        onCheckEmailAvailable: cubit.checkEmailAvailable,
      ),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee updated successfully.')),
      );
    }
  }

  Future<void> _confirmDelete(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteEmployeeDialog(employee: employee),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final failure =
        await context.read<EmployeeListCubit>().removeEmployee(employee.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? 'Removed ${employee.fullName}.'
              : failure.message,
        ),
      ),
    );
  }

  VoidCallback? _resolveThemeToggle(BuildContext context) {
    try {
      final themeCubit = context.read<ThemeCubit>();
      return themeCubit.toggleTheme;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final onToggleTheme = _resolveThemeToggle(context);

    return BlocBuilder<EmployeeListCubit, EmployeeListState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final useSidebar = constraints.maxWidth >= 900;

            return Scaffold(
              bottomNavigationBar: useSidebar
                  ? null
                  : MobileSectionNavBar(
                      selectedSection: state.section,
                      onSectionSelected: (section) =>
                          context.read<EmployeeListCubit>().setSection(section),
                    ),
              body: useSidebar
                  ? Row(
                      children: [
                        AppSidebar(
                          stats: state.stats,
                          status: state.status,
                          selectedSection: state.section,
                          onSectionSelected: (section) => context
                              .read<EmployeeListCubit>()
                              .setSection(section),
                          onAddEmployee: _openCreateDialog,
                          onRefresh: () =>
                              context.read<EmployeeListCubit>().loadEmployees(),
                          onToggleTheme: onToggleTheme,
                        ),
                        Expanded(
                          child: EmployeeDirectoryBody(
                            state: state,
                            searchController: _searchController,
                            showMobileHeader: false,
                            onSearchChanged: _onSearchChanged,
                            onClearSearch: () {
                              _searchController.clear();
                              context
                                  .read<EmployeeListCubit>()
                                  .setSearchQuery('');
                            },
                            onFilterSelected: (filter) => context
                                .read<EmployeeListCubit>()
                                .setFilter(filter),
                            onDepartmentChanged: (dept) => context
                                .read<EmployeeListCubit>()
                                .setDepartment(dept),
                            onOpenDepartment: (dept) => context
                                .read<EmployeeListCubit>()
                                .openDepartmentInDirectory(dept),
                            onViewModeChanged: (mode) => context
                                .read<EmployeeListCubit>()
                                .setViewMode(mode),
                            onPageChanged: (page) =>
                                context.read<EmployeeListCubit>().goToPage(page),
                            onPerPageChanged: (perPage) => context
                                .read<EmployeeListCubit>()
                                .setPerPage(perPage),
                            onLoadMore: () => context
                                .read<EmployeeListCubit>()
                                .loadNextPage(),
                            onRefresh: () => context
                                .read<EmployeeListCubit>()
                                .loadEmployees(
                                  showLoading: false,
                                  resetToFirstPage: true,
                                ),
                            onRetry: () => context
                                .read<EmployeeListCubit>()
                                .loadEmployees(),
                            onAddEmployee: _openCreateDialog,
                            onEditEmployee: _openEditDialog,
                            onToggleStatus: (employee) => context
                                .read<EmployeeListCubit>()
                                .toggleStatus(employee),
                            onDeleteEmployee: _confirmDelete,
                            onToggleTheme: onToggleTheme,
                          ),
                        ),
                      ],
                    )
                  : EmployeeDirectoryBody(
                      state: state,
                      searchController: _searchController,
                      showMobileHeader: true,
                      onSearchChanged: _onSearchChanged,
                      onClearSearch: () {
                        _searchController.clear();
                        context.read<EmployeeListCubit>().setSearchQuery('');
                      },
                      onFilterSelected: (filter) =>
                          context.read<EmployeeListCubit>().setFilter(filter),
                      onDepartmentChanged: (dept) =>
                          context.read<EmployeeListCubit>().setDepartment(dept),
                      onOpenDepartment: (dept) => context
                          .read<EmployeeListCubit>()
                          .openDepartmentInDirectory(dept),
                      onViewModeChanged: (mode) =>
                          context.read<EmployeeListCubit>().setViewMode(mode),
                      onPageChanged: (page) =>
                          context.read<EmployeeListCubit>().goToPage(page),
                      onPerPageChanged: (perPage) =>
                          context.read<EmployeeListCubit>().setPerPage(perPage),
                      onLoadMore: () =>
                          context.read<EmployeeListCubit>().loadNextPage(),
                      onRefresh: () => context
                          .read<EmployeeListCubit>()
                          .loadEmployees(
                            showLoading: false,
                            resetToFirstPage: true,
                          ),
                      onRetry: () =>
                          context.read<EmployeeListCubit>().loadEmployees(),
                      onAddEmployee: _openCreateDialog,
                      onEditEmployee: _openEditDialog,
                      onToggleStatus: (employee) => context
                          .read<EmployeeListCubit>()
                          .toggleStatus(employee),
                      onDeleteEmployee: _confirmDelete,
                      onToggleTheme: onToggleTheme,
                    ),
            );
          },
        );
      },
    );
  }
}

class EmployeeDirectoryBody extends StatelessWidget {
  const EmployeeDirectoryBody({
    super.key,
    required this.state,
    required this.searchController,
    required this.showMobileHeader,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterSelected,
    required this.onDepartmentChanged,
    required this.onOpenDepartment,
    required this.onViewModeChanged,
    required this.onPageChanged,
    required this.onPerPageChanged,
    required this.onLoadMore,
    required this.onRefresh,
    required this.onRetry,
    required this.onAddEmployee,
    required this.onEditEmployee,
    required this.onToggleStatus,
    required this.onDeleteEmployee,
    this.onToggleTheme,
  });

  final EmployeeListState state;
  final TextEditingController searchController;
  final bool showMobileHeader;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<EmployeeFilter> onFilterSelected;
  final ValueChanged<String?> onDepartmentChanged;
  final ValueChanged<String> onOpenDepartment;
  final ValueChanged<EmployeeViewMode> onViewModeChanged;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onAddEmployee;
  final ValueChanged<Employee> onEditEmployee;
  final ValueChanged<Employee> onToggleStatus;
  final ValueChanged<Employee> onDeleteEmployee;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final isDirectory = state.section == ConsoleSection.directory;
    final isVeterans = state.section == ConsoleSection.highExperienced;
    final isDepartments = state.section == ConsoleSection.departments;

    return Column(
      children: [
        if (showMobileHeader)
          MobileTopBar(
            onRefresh: () => onRefresh(),
            onAddEmployee: onAddEmployee,
            onToggleTheme: onToggleTheme,
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: showMobileHeader,
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (showMobileHeader &&
                    !isDepartments &&
                    notification.metrics.maxScrollExtent > 0 &&
                    notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 220) {
                  onLoadMore();
                }
                return false;
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding =
                      constraints.maxWidth < 480 ? 14.0 : 22.0;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 18,
                        ),
                        children: [
                          if (!showMobileHeader) ...[
                            DirectoryDesktopHeader(section: state.section),
                            const SizedBox(height: 18),
                          ],
                          if (isDirectory) ...[
                            EmployeeStatsBar(
                              stats: state.stats,
                              selectedFilter: state.filter,
                              onFilterSelected: onFilterSelected,
                            ),
                            const SizedBox(height: 18),
                          ],
                          if (isVeterans) ...[
                            HighExperiencedSummaryBanner(
                              stats: state.stats,
                              employees: state.employees,
                            ),
                            const SizedBox(height: 18),
                          ],
                          if (!isDepartments) ...[
                            EmployeeFilterToolbar(
                              searchController: searchController,
                              selectedFilter: state.filter,
                              departments: state.stats.departments,
                              selectedDepartment: state.selectedDepartment,
                              viewMode: state.viewMode,
                              onSearchChanged: onSearchChanged,
                              onClearSearch: onClearSearch,
                              onFilterSelected: onFilterSelected,
                              onDepartmentChanged: onDepartmentChanged,
                              onViewModeChanged: onViewModeChanged,
                              showFilterChips: isDirectory,
                              showViewModeToggle: !showMobileHeader,
                            ),
                            const SizedBox(height: 20),
                            EmployeeDirectorySection(
                              state: state,
                              allowListView: !showMobileHeader,
                              onRetry: onRetry,
                              onEditEmployee: onEditEmployee,
                              onToggleStatus: onToggleStatus,
                              onDeleteEmployee: onDeleteEmployee,
                            ),
                            if (state.status == EmployeeListStatus.loaded &&
                                state.stats.filteredCount > 0) ...[
                              const SizedBox(height: 16),
                              if (showMobileHeader)
                                ScrollPaginationFooter(
                                  isLoadingMore: state.isLoadingMore,
                                  hasMore: state.stats.hasMore,
                                  loadedCount: state.employees.length,
                                  totalCount: state.stats.filteredCount,
                                  onLoadMore: onLoadMore,
                                )
                              else
                                EmployeePaginationBar(
                                  currentPage: state.stats.currentPage,
                                  lastPage: state.stats.lastPage,
                                  perPage: state.stats.perPage,
                                  totalItems: state.stats.filteredCount,
                                  visibleCount: state.employees.length,
                                  onPageChanged: onPageChanged,
                                  onPerPageChanged: onPerPageChanged,
                                ),
                            ],
                          ] else
                            DepartmentsOverviewView(
                              state: state,
                              onRetry: onRetry,
                              onSelectDepartment: onOpenDepartment,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        ),
      ],
    );
  }
}

class DirectoryDesktopHeader extends StatelessWidget {
  const DirectoryDesktopHeader({
    super.key,
    required this.section,
  });

  final ConsoleSection section;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    final (String title, String subtitle) = switch (section) {
      ConsoleSection.directory => (
          'Employee Directory',
          'High Experienced team members (active > 5 years) are highlighted with a green badge.',
        ),
      ConsoleSection.highExperienced => (
          'High Experienced Staff',
          'Active Zylu employees who have completed more than 5 years with the organization.',
        ),
      ConsoleSection.departments => (
          'Departments Overview',
          'Headcount and High Experienced distribution across departments. Select any department to view its team.',
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: themeExt.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            color: themeExt.textSecondary,
          ),
        ),
      ],
    );
  }
}
