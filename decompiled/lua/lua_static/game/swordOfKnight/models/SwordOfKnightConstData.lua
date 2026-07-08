--[[
Description: 骑士之剑常量数据
Author: HanXiaoQiang
Date: 2020-08-11 17:08:45
LastEditTime: 2020-08-12 17:14:46
LastEditors: HanXiaoQiang
--]]

local SwordOfKnightConstData = SwordOfKnightConstData or {}


--界面通知
SwordOfKnightConstData.NOTIFI = {
	--网络消息
	SOKWearListS = 'SOKWearListS',--石中剑列表
	SOKLevelUpS = 'SOKLevelUpS',--石中剑升级
	SOKActiveS = 'SOKActiveS',--石中剑激活

	--逻辑消息
	UpdateMainView = 'UpdateMainView',--刷新主页面
	SOKSSelectIdx = 'SOKSSelectIdx',--石中剑选择界面选中某一项
    Bag_Cell_Touched = "SwordPartBagCell_Touched",
    Bag_View_Refresh = "SwordPartBagView_Refresh",
}

--石中剑部件位置
SwordOfKnightConstData.SwordPartPos = {
    [1] = {ccp(0,280),ccp(190,215),ccp(255,20),ccp(190,-168),ccp(0,-280),ccp(-190,-168),ccp(-255,20),ccp(-190,215)},
    [2] = {ccp(190,215),ccp(190,-168),ccp(-190,-168),ccp(-190,215)}
}

return SwordOfKnightConstData