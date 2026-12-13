import 'package:flutter/material.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_card.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Scaffold(
      backgroundColor: c.isDark ? c.background : GlassBackground.lightCanvas,
      appBar: _buildAppBar(context, c),
      body: GlassBackground(
        showTopCircle: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(c),
                const SizedBox(height: 20),
                _buildHeroSection(c),
                const SizedBox(height: 20),
                _buildSectionsList(c),
                const SizedBox(height: 28),
                _buildActionButtons(context, c),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppColors c) {
    return AppBar(
      backgroundColor: c.primary,
      elevation: 0,
      leading: const SizedBox.shrink(),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: Colors.white.withValues(alpha: 0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.30)),
            ),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              icon: Icon(
                Icons.arrow_forward_rounded,
                color: c.onPrimary,
                size: 22,
              ),
              onPressed: () => Navigator.pop(context),
              splashRadius: 24,
            ),
          ),
        ),
      ],
      title: Text(
        'الشروط والأحكام',
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: c.onPrimary,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildHeader(AppColors c) {
    return GlassSurface(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.gavel_rounded,
              color: c.onPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الشروط والأحكام',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.update_rounded,
                      size: 14,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'آخر تحديث: 10 أغسطس 2026',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        color: c.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(AppColors c) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: c.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                'مرحباً بك في NextStep AI',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'باستخدامك لهذه المنصة، فإنك توافق على الالتزام بالشروط والأحكام التالية. '
            'يرجى قراءة هذه الشروط بعناية قبل استخدام المنصة.\n\n'
            'NextStep AI هي منصة ذكية للإرشاد الأكاديمي والمهني تهدف إلى مساعدة الطلاب '
            'في اختيار مساراتهم الأكاديمية والمهنية باستخدام الذكاء الاصطناعي.',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              height: 1.8,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionsList(AppColors c) {
    return Column(
      children: [
        _buildSection(
          c: c,
          title: 'الحساب والتسجيل',
          icon: Icons.account_circle_outlined,
          iconColor: c.info,
          items: const [
            'يجب أن تكون المعلومات التي تقدمها عند التسجيل صحيحة وكاملة.',
            'أنت المسؤول عن الحفاظ على سرية بيانات حسابك وكلمة المرور.',
            'يحق لـ NextStep AI تعليق أو إنهاء حسابك في حال مخالفة هذه الشروط.',
            'يجب أن يكون عمرك 16 عاماً على الأقل لاستخدام المنصة.',
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          c: c,
          title: 'البيانات والخصوصية',
          icon: Icons.privacy_tip_outlined,
          iconColor: c.purple,
          items: const [
            'نقوم بجمع البيانات التي تقدمها لتقديم توصيات دقيقة ومخصصة.',
            'لا نشارك بياناتك الشخصية مع أطراف ثالثة دون موافقتك.',
            'يمكنك طلب حذف بياناتك في أي وقت عن طريق التواصل معنا.',
            'نستخدم تقنيات تشفير متقدمة لحماية بياناتك.',
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          c: c,
          title: 'المحتوى والملكية الفكرية',
          icon: Icons.copyright_outlined,
          iconColor: c.accent,
          items: const [
            'جميع المحتويات على المنصة محمية بحقوق الملكية الفكرية.',
            'يُمنع نسخ أو توزيع أي محتوى دون إذن صريح.',
            'التوصيات المقدمة هي لأغراض إرشادية وليست ملزمة.',
            'قد تختلف دقة التوصيات بناءً على دقة البيانات المدخلة.',
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          c: c,
          title: 'إخلاء المسؤولية',
          icon: Icons.warning_amber_rounded,
          iconColor: c.warning,
          items: const [
            'المنصة تقدم توصيات بناءً على تحليل البيانات، وهي ليست بديلاً عن الاستشارة المهنية.',
            'NextStep AI ليست مسؤولة عن أي قرارات تتخذها بناءً على التوصيات.',
            'لا نضمن دقة المعلومات المقدمة من قبل الجامعات والمؤسسات التعليمية.',
            'استخدام المنصة يكون على مسؤوليتك الشخصية.',
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          c: c,
          title: 'التعديلات على الشروط',
          icon: Icons.update_outlined,
          iconColor: c.primary,
          items: const [
            'يحق لـ NextStep AI تعديل هذه الشروط في أي وقت.',
            'سيتم إعلامك بأي تغييرات جوهرية عبر البريد الإلكتروني.',
            'استمرارك في استخدام المنصة بعد التعديل يعني موافقتك على الشروط الجديدة.',
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          c: c,
          title: 'التواصل معنا',
          icon: Icons.email_outlined,
          iconColor: c.danger,
          items: const [
            'إذا كان لديك أي أسئلة أو استفسارات حول هذه الشروط، يرجى التواصل معنا عبر البريد الإلكتروني:',
            'nextstepai12@gmail.com',
          ],
        ),
      ],
    );
  }

  Widget _buildSection({
    required AppColors c,
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<String> items,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: iconColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 13.5,
                          height: 1.6,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppColors c) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 22),
                SizedBox(width: 10),
                Text(
                  'أوافق على الشروط والأحكام',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(
            foregroundColor: c.textSecondary,
            textStyle: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_forward_rounded, size: 18),
              SizedBox(width: 6),
              Text('الرجوع'),
            ],
          ),
        ),
      ],
    );
  }
}
