import 'package:flutter/material.dart';
import 'package:postads_app/models/match_model.dart';
import 'package:postads_app/services/match_service.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final MatchService _matchService = MatchService();
  List<Match> _matches = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Mock current user ID (in real app, get from auth service)
      const currentUserId = 1;
      final matches = await _matchService.getMatchesForUser(currentUserId);
      setState(() {
        _matches = matches;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load matches: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Matches'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMatches,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _matches.isEmpty
              ? _buildEmptyState()
              : _buildMatchesList(),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No matches yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Post an ad to start finding matches!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _matches.length,
      itemBuilder: (context, index) {
        final match = _matches[index];
        return MatchCard(
          match: match,
          onViewMatch: () => _showMatchDetails(match),
          onUpdateStatus: (status) => _updateMatchStatus(match.id!, status),
        );
      },
    );
  }

  void _showMatchDetails(Match match) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Match Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (match.ad != null) ...[
                Text(
                  'Ad: ${match.ad!.title}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Description: ${match.ad!.description}',
                  style: const TextStyle(fontSize: 14),
                ),
                if (match.ad!.price != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Price: \$${match.ad!.price!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              Text(
                'Match Score: ${match.matchScore.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                match.matchReason ?? 'Good match',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                'Matched with: ${match.matchedUser?.username ?? 'Unknown User'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateMatchStatus(int matchId, MatchStatus status) async {
    try {
      await _matchService.updateMatchStatus(matchId, status);
      
      // Update local state
      setState(() {
        final matchIndex = _matches.indexWhere((m) => m.id == matchId);
        if (matchIndex != -1) {
          _matches[matchIndex] = _matches[matchIndex].copyWith(status: status);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Match status updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }
}

class MatchCard extends StatelessWidget {
  final Match match;
  final VoidCallback onViewMatch;
  final Function(MatchStatus) onUpdateStatus;

  const MatchCard({
    super.key,
    required this.match,
    required this.onViewMatch,
    required this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match score and type
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getMatchTypeColor(match.matchType),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${match.matchScore.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(match.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Match reason
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    match.matchReason ?? 'Good match',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (match.ad != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Ad: ${match.ad!.title}',
                      style: const TextStyle(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Matched user info
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: match.matchedUser?.avatarUrl != null
                      ? NetworkImage(match.matchedUser!.avatarUrl!)
                      : null,
                  child: match.matchedUser?.avatarUrl == null
                      ? Text(
                          match.matchedUser?.username.isNotEmpty == true
                              ? match.matchedUser!.username[0].toUpperCase()
                              : 'U',
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.matchedUser?.username ?? 'Unknown User',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        match.matchedUser?.email ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onViewMatch(),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('View', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showStatusDialog(context),
                    icon: const Icon(Icons.check, size: 16),
                    label: Text(
                      _getStatusText(match.status),
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getStatusColor(match.status),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getMatchTypeColor(MatchType type) {
    switch (type) {
      case MatchType.instant:
        return Colors.purple;
      case MatchType.category:
        return Colors.blue;
      case MatchType.location:
        return Colors.green;
      case MatchType.price:
        return Colors.orange;
      case MatchType.keywords:
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(MatchStatus status) {
    switch (status) {
      case MatchStatus.pending:
        return 'Interested';
      case MatchStatus.viewed:
        return 'Viewed';
      case MatchStatus.interested:
        return 'Interested';
      case MatchStatus.notInterested:
        return 'Not Interested';
      case MatchStatus.contacted:
        return 'Contacted';
      default:
        return 'Update';
    }
  }

  Color _getStatusColor(MatchStatus status) {
    switch (status) {
      case MatchStatus.pending:
        return Colors.blue;
      case MatchStatus.viewed:
        return Colors.grey;
      case MatchStatus.interested:
        return Colors.green;
      case MatchStatus.notInterested:
        return Colors.red;
      case MatchStatus.contacted:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  void _showStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Match Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Interested'),
              leading: const Icon(Icons.thumb_up),
              onTap: () {
                Navigator.pop(context);
                onUpdateStatus(MatchStatus.interested);
              },
            ),
            ListTile(
              title: const Text('Not Interested'),
              leading: const Icon(Icons.thumb_down),
              onTap: () {
                Navigator.pop(context);
                onUpdateStatus(MatchStatus.notInterested);
              },
            ),
            ListTile(
              title: const Text('Contacted'),
              leading: const Icon(Icons.message),
              onTap: () {
                Navigator.pop(context);
                onUpdateStatus(MatchStatus.contacted);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
