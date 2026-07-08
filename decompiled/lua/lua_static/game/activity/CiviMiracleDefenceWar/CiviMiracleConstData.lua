--@Description: 文明奇迹保卫战常量数据文件
--@Author: HanXiaoQiang
--@Date: 2019-12-17 12:02:36
--@LastEditTime: 2019-12-17 12:03:03
--@LastEditors: HanXiaoQiang

CiviMiracleConstData = CiviMiracleConstData or {}

CiviMiracleConstData.activityId = "57484" --活动ID
CiviMiracleConstData.activityType = 91  --活动类型
CiviMiracleConstData.dynamicRes = "MiracleDefence_face" --动态资源
CiviMiracleConstData.functionOnKey = "civilMiracleDef" --开关

--------------------------消息通知NotificationKey start--------------------------
CiviMiracleConstData.openMainView = "msg.CiviMiracleDefenceMainView.openView" --打开主界面
CiviMiracleConstData.refreshMainView = "msg.CiviMiracleDefenceMainView.refresh" --刷新主界面
CiviMiracleConstData.refreshDetailNode = "msg.CiviMiracleDefenceDetailNode.refresh" --活动详情刷新
CiviMiracleConstData.refreshMiracleBuildInfo = "msg.CiviMiracleDefenceBuildInfoNode.refresh" --联盟奇迹建筑HP,波次更新
CiviMiracleConstData.refreshReportView = "msg.CiviMiracleDefenceReportView.refresh" --刷新战争记录界面
CiviMiracleConstData.refreshMarchDetailView = "msg.CiviMiracleDefenceMarchDetialView.refresh" --刷新防守信息界面
CiviMiracleConstData.signSuccess = "msg.CiviMiracleDefenceSignView.signSuccess" --报名成功
CiviMiracleConstData.openMail = "msg.CiviMiracleDefenceReportView.openMail" --拉取到邮件
--TODO
--------------------------消息通知NotificationKey   end--------------------------

---活动进度
CiviMiracleConstData.StageType={
    Invalid = -1,
    Prepare = 0,--准备阶段,尚不能开启
    Sign = 1, --报名开启阶段
    Defence = 2, --防守阶段
    Result = 3, --结算阶段
}

---请求协议CommandMessage
CiviMiracleConstData.MESSAGE_TYPE = {
     [1] = "civiMiracleDefence.base" --请求基础数据信息消息,
    ,[2] = "civiMiracleDefence.sign" --开启挑战
    ,[3] = "clientRecord.set" --引导记录,是个已有协议
    ,[4] = "civiMiracleDefence.history" --战争记录
    ,[5] = "world.get.occupied.troops" --防守信息
    ,[6] = "mail.read" --拉邮件
}

---后台推送
CiviMiracleConstData.PUSH_TYPE = {
    [1] = "push.user.cividef"--同步波次，血量
}

--关卡挑战状态
CiviMiracleConstData.MissionType = {
    Pass = 0, --已解锁
    Sign = 1, --可挑战
    Unlock = 2 --未解锁
}

---引导记录值
CiviMiracleConstData.guideKey = "guide_civiMiracleDefence_key"

---挑战关卡XML表
CiviMiracleConstData.missionXMLName = "civilMiracleDef_level"
---结算奖励表
CiviMiracleConstData.rewardXMLName = "miracle_defence_reward"
---可开启活动的联盟等级
CiviMiracleConstData.allianceRankLimit = 4


