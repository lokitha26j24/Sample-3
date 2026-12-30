import '../models/community_post.dart';

abstract final class CommunityRepository {
  static const List<CommunityPost> posts = [
    CommunityPost(
      id: 'post_1',
      title: 'Tips for faster Aadhaar address update',
      content: 'Uploading a clear PDF of your utility bill or rental agreement helps avoid verification delays. Double-check the spelling of your street name.',
      authorName: 'Ananya Nair',
      authorRole: 'Verified Citizen',
      category: 'Identity Services',
      postedDate: '2026-12-28',
      repliesCount: 12,
    ),
    CommunityPost(
      id: 'post_2',
      title: 'Documents needed for Senior Citizen Pension',
      content: 'Make sure your bank passbook copy is clearly legible and linked to DBT before submitting your pension enrollment form.',
      authorName: 'Ramesh Iyer',
      authorRole: 'Community Helper',
      category: 'Welfare Schemes',
      postedDate: '2026-12-27',
      repliesCount: 8,
    ),
    CommunityPost(
      id: 'post_3',
      title: 'How long did your Income Certificate take?',
      content: 'I submitted my application last Monday and wanted to check typical turnaround times for revenue officer verification.',
      authorName: 'Meera Kulkarni',
      authorRole: 'Citizen',
      category: 'Certificates',
      postedDate: '2026-12-26',
      repliesCount: 5,
    ),
  ];
}
