import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/services/api_service.dart';
import 'package:saveitai/models/media_content.dart';

import '../../../core/app_export.dart';

class SearchBarWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final Function() onVoiceSearch;
  final Function() onFilterTap;
  final List<String> recentSearches;
  final Function(String) onRecentSearchTap;
  final void Function(String)? onSearch;
  final void Function(List<MediaContent>) onSearchResults; // <-- Add this
  final bool hasActiveFilters; // <-- Add this for red indicator

  const SearchBarWidget({
    Key? key,
    required this.controller,
    required this.onChanged,
    required this.onVoiceSearch,
    required this.onFilterTap,
    required this.recentSearches,
    required this.onRecentSearchTap,
    this.onSearch,
    required this.onSearchResults, // <-- Add this
    this.hasActiveFilters = false, // <-- Add this
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  bool _showSuggestions = false;
  bool _isLoading = false; // <-- Add loading state
  final FocusNode _focusNode = FocusNode();
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _showSuggestions = _focusNode.hasFocus && widget.recentSearches.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSearch(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final results = await _apiService.search(text: query);
      widget.onSearchResults(results);
    } catch (e) {
      widget.onSearchResults([]); // Optionally handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      widget.onChanged(value);
                      setState(() {
                        _showSuggestions = value.isEmpty && widget.recentSearches.isNotEmpty;
                      });
                    },
                    onSubmitted: (value) {
                      widget.onSearch?.call(value);
                      _handleSearch(value);
                      _focusNode.unfocus(); // Dismiss keyboard after search
                    },
                    decoration: InputDecoration(
                      hintText: 'Search your saved content...',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'search',
                          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ),
                      suffixIcon: _isLoading
                          ? Padding(
                              padding: EdgeInsets.all(2.w),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : Padding(
                              padding: EdgeInsets.all(2.w),
                              child: GestureDetector(
                                onTap: () {
                                  widget.onVoiceSearch();
                                },
                                child: Container(
                                  padding: EdgeInsets.all(2.w),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightTheme.colorScheme.primary.withAlpha(25),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: CustomIconWidget(
                                    iconName: 'mic',
                                    color: AppTheme.lightTheme.colorScheme.primary,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.w),
                    ),
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              GestureDetector(
                onTap: () {
                  widget.onFilterTap();
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomIconWidget(
                        iconName: 'tune',
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    // Red indicator dot when filters are active
                    if (widget.hasActiveFilters)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_showSuggestions && widget.recentSearches.isNotEmpty)
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Text(
                    'Recent Searches',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                ...widget.recentSearches
                    .take(5)
                    .map((search) => ListTile(
                          leading: CustomIconWidget(
                            iconName: 'history',
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            size: 18,
                          ),
                          title: Text(
                            search,
                            style: AppTheme.lightTheme.textTheme.bodyMedium,
                          ),
                          onTap: () {
                            widget.onRecentSearchTap(search);
                            setState(() {
                              _showSuggestions = false;
                            });
                          },
                        ))
                    .toList(),
              ],
            ),
          ),
      ],
    );
  }
}
