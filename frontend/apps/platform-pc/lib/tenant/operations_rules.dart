/// 商业运营默认规则范围：业务端全部应用。
const defaultOperationsRuleApplicationIds = <String>{
  'APP-0001',
  'APP-0002',
  'APP-0003',
  'APP-0004',
};

class CustomerRuleConfig {
  const CustomerRuleConfig({
    this.applicationIds = defaultOperationsRuleApplicationIds,
    this.reviewNewCustomers = true,
    this.defaultPlan = '基础版',
    this.maxMembers = 50,
    this.requireAdminMfa = true,
    this.sessionHours = 8,
  });

  final Set<String> applicationIds;
  final bool reviewNewCustomers;
  final String defaultPlan;
  final int maxMembers;
  final bool requireAdminMfa;
  final int sessionHours;

  CustomerRuleConfig copyWith({
    Set<String>? applicationIds,
    bool? reviewNewCustomers,
    String? defaultPlan,
    int? maxMembers,
    bool? requireAdminMfa,
    int? sessionHours,
  }) {
    return CustomerRuleConfig(
      applicationIds: applicationIds ?? this.applicationIds,
      reviewNewCustomers: reviewNewCustomers ?? this.reviewNewCustomers,
      defaultPlan: defaultPlan ?? this.defaultPlan,
      maxMembers: maxMembers ?? this.maxMembers,
      requireAdminMfa: requireAdminMfa ?? this.requireAdminMfa,
      sessionHours: sessionHours ?? this.sessionHours,
    );
  }
}

class TeamRuleConfig {
  const TeamRuleConfig({
    this.applicationIds = defaultOperationsRuleApplicationIds,
    this.defaultRole = '成员',
    this.inviteExpiryDays = 7,
    this.allowJoinRequests = false,
    this.maxMembers = 50,
    this.requireAdminMfa = true,
    this.allowGrantApplicationPermissions = true,
  });

  final Set<String> applicationIds;
  final String defaultRole;
  final int inviteExpiryDays;
  final bool allowJoinRequests;
  final int maxMembers;
  final bool requireAdminMfa;
  final bool allowGrantApplicationPermissions;

  TeamRuleConfig copyWith({
    Set<String>? applicationIds,
    String? defaultRole,
    int? inviteExpiryDays,
    bool? allowJoinRequests,
    int? maxMembers,
    bool? requireAdminMfa,
    bool? allowGrantApplicationPermissions,
  }) {
    return TeamRuleConfig(
      applicationIds: applicationIds ?? this.applicationIds,
      defaultRole: defaultRole ?? this.defaultRole,
      inviteExpiryDays: inviteExpiryDays ?? this.inviteExpiryDays,
      allowJoinRequests: allowJoinRequests ?? this.allowJoinRequests,
      maxMembers: maxMembers ?? this.maxMembers,
      requireAdminMfa: requireAdminMfa ?? this.requireAdminMfa,
      allowGrantApplicationPermissions:
          allowGrantApplicationPermissions ??
          this.allowGrantApplicationPermissions,
    );
  }
}

class ApplicationRuleConfig {
  const ApplicationRuleConfig({
    this.applicationIds = defaultOperationsRuleApplicationIds,
    this.requireLowercaseKey = true,
    this.allowCustomerCreatedApps = false,
    this.approveHighRiskPermissions = true,
    this.defaultStatus = '运行中',
    this.defaultPermissions = const {'应用查看', '成员访问'},
  });

  final Set<String> applicationIds;
  final bool requireLowercaseKey;
  final bool allowCustomerCreatedApps;
  final bool approveHighRiskPermissions;
  final String defaultStatus;
  final Set<String> defaultPermissions;

  ApplicationRuleConfig copyWith({
    Set<String>? applicationIds,
    bool? requireLowercaseKey,
    bool? allowCustomerCreatedApps,
    bool? approveHighRiskPermissions,
    String? defaultStatus,
    Set<String>? defaultPermissions,
  }) {
    return ApplicationRuleConfig(
      applicationIds: applicationIds ?? this.applicationIds,
      requireLowercaseKey: requireLowercaseKey ?? this.requireLowercaseKey,
      allowCustomerCreatedApps:
          allowCustomerCreatedApps ?? this.allowCustomerCreatedApps,
      approveHighRiskPermissions:
          approveHighRiskPermissions ?? this.approveHighRiskPermissions,
      defaultStatus: defaultStatus ?? this.defaultStatus,
      defaultPermissions: defaultPermissions ?? this.defaultPermissions,
    );
  }
}

class QualificationRuleConfig {
  const QualificationRuleConfig({
    this.applicationIds = defaultOperationsRuleApplicationIds,
    this.requireReview = true,
    this.allowReuseApproved = true,
    this.blockUnapprovedApplications = true,
    this.expiryWarningDays = 30,
    this.requireCorporateLicense = true,
    this.requireLegalId = true,
  });

  final Set<String> applicationIds;
  final bool requireReview;
  final bool allowReuseApproved;
  final bool blockUnapprovedApplications;
  final int expiryWarningDays;
  final bool requireCorporateLicense;
  final bool requireLegalId;

  QualificationRuleConfig copyWith({
    Set<String>? applicationIds,
    bool? requireReview,
    bool? allowReuseApproved,
    bool? blockUnapprovedApplications,
    int? expiryWarningDays,
    bool? requireCorporateLicense,
    bool? requireLegalId,
  }) {
    return QualificationRuleConfig(
      applicationIds: applicationIds ?? this.applicationIds,
      requireReview: requireReview ?? this.requireReview,
      allowReuseApproved: allowReuseApproved ?? this.allowReuseApproved,
      blockUnapprovedApplications:
          blockUnapprovedApplications ?? this.blockUnapprovedApplications,
      expiryWarningDays: expiryWarningDays ?? this.expiryWarningDays,
      requireCorporateLicense:
          requireCorporateLicense ?? this.requireCorporateLicense,
      requireLegalId: requireLegalId ?? this.requireLegalId,
    );
  }
}

class SubscriptionRuleConfig {
  const SubscriptionRuleConfig({
    this.applicationIds = defaultOperationsRuleApplicationIds,
    this.allowTrial = true,
    this.trialDays = 14,
    this.defaultAutoRenew = true,
    this.requirePlanChangeReview = true,
    this.requireCancelReview = true,
    this.cancelNoticeDays = 7,
    this.maxInstancesPerTenant = 5,
  });

  final Set<String> applicationIds;
  final bool allowTrial;
  final int trialDays;
  final bool defaultAutoRenew;
  final bool requirePlanChangeReview;
  final bool requireCancelReview;
  final int cancelNoticeDays;
  final int maxInstancesPerTenant;

  SubscriptionRuleConfig copyWith({
    Set<String>? applicationIds,
    bool? allowTrial,
    int? trialDays,
    bool? defaultAutoRenew,
    bool? requirePlanChangeReview,
    bool? requireCancelReview,
    int? cancelNoticeDays,
    int? maxInstancesPerTenant,
  }) {
    return SubscriptionRuleConfig(
      applicationIds: applicationIds ?? this.applicationIds,
      allowTrial: allowTrial ?? this.allowTrial,
      trialDays: trialDays ?? this.trialDays,
      defaultAutoRenew: defaultAutoRenew ?? this.defaultAutoRenew,
      requirePlanChangeReview:
          requirePlanChangeReview ?? this.requirePlanChangeReview,
      requireCancelReview: requireCancelReview ?? this.requireCancelReview,
      cancelNoticeDays: cancelNoticeDays ?? this.cancelNoticeDays,
      maxInstancesPerTenant:
          maxInstancesPerTenant ?? this.maxInstancesPerTenant,
    );
  }
}
