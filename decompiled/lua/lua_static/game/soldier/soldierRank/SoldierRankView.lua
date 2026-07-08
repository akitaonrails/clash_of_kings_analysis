--@Description: 士兵排行榜
--@Author: HanXiaoQiang
--@Date: 2019-08-21 15:49:22
local SoldierRankView = class("SoldierRankView",
	function() 
		return PopupBaseView:create()
	end
)

local soldierRankCtl = require("game.soldier.soldierRank.SoldierRankController").getInstance()

function SoldierRankView:create()
	local view = SoldierRankView.new()
	Drequire("game.soldier.soldierRank.SoldierRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function SoldierRankView:initView()		
	if FunOpenController:isUnlock("fun_soldierRank", true) == false then
		return false
	end
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace/2)
	end		
	self.isDataBack = false
	self:onClickMyCityBtn()
	return true
end

function SoldierRankView:onEnter()
	self:setTitleName(getLang("9711475"))
	local function callback1() self:updateUI() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg.soldier.rank.data")
end

function SoldierRankView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.soldier.rank.data")
end

function SoldierRankView:closeSelfView()
	PopupViewController:call("removePopupView", self)
end

function SoldierRankView:onClickMyCityBtn()
	self.ui.m_myCityBtn:setEnabled(false)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(true)
	self.ui.m_heroInfoNode:setVisible(true)

	if self.isDataBack == false then
		soldierRankCtl:requestRankData()
	end
end

function SoldierRankView:onClickGlobalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myCityBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(false)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)

	local configLocal = {
		name = "soldier_theme_rank",
		id = "35366010"
	}
	local _layer = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
			configLocal.id, configLocal.name, self.ui.m_rankNode:getContentSize()
		)
	self.ui.m_rankNode:addChild(_layer)
end

function SoldierRankView:onClickLocalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myCityBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(false)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	local configLocal = {
		name = "soldier_theme_rank",
		id = "35366011"
	}
	local _layer = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
			configLocal.id, configLocal.name, self.ui.m_rankNode:getContentSize()
		)
	self.ui.m_rankNode:addChild(_layer)
end

function SoldierRankView:updateUI()
    self.isDataBack = true
    --头像设置
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)  
    -- 全服排名
    local _globalRank = soldierRankCtl.myGlobalRankNum
    if _globalRank <= 0 then
        self.ui.m_rankGlobal:setString(getLang("138014"))	--182079=全服排名	138014=当前没有排名		
    else
        self.ui.m_rankGlobal:setString(getLang("182079")..": ".. CC_CMDITOAL(_globalRank))--182079=全服排名
    end
    -- 本服排名
    local _localRank = soldierRankCtl.myLocalRankNum
    if _localRank <= 0 then
        self.ui.m_rankLocal:setString(getLang("138014"))	--182080=本服排名	138014=当前没有排名	
    else		
        self.ui.m_rankLocal:setString(getLang("182080")..": ".. CC_CMDITOAL(_localRank))--182080=本服排名
    end
    -- 本期总积分
    local _totalScore = soldierRankCtl.myScoreNum
	self.ui.m_valuePower:setString(CC_CMDITOAL(_totalScore))
	--滑动条
	local data = soldierRankCtl:getSoldierRankData()
	self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
	--积分规则
	self.ruleData = soldierRankCtl:getRuleData()
	for k,v in pairs(self.ruleData) do
		v.parent = self
	end
	self.ui:setTableViewDataSource("m_scoreTbl",self.ruleData)

end

function SoldierRankView:onClickShow(index)
	local index = math.min(index,#self.ruleData)
	local info = self.ruleData[index]
	local cellNum = #info.data
	info.isOpen = not info.isOpen
	local offset_y = info.isOpen and cellNum*-53 or cellNum*53
	local contentOffset = self.ui.m_scoreTbl:getContentOffset()
	self.ui:setTableViewDataSource("m_scoreTbl",self.ruleData)
	self.ui.m_scoreTbl:setContentOffset(ccp(0,contentOffset.y+offset_y))
end

function SoldierRankView:cellSizeForTable(tab,idx)
	local normal_height = 85
	local pointCell_height = 53
	local cellNum = 0
	local index = math.min(idx + 1,#self.ruleData)
	local info = self.ruleData[index]
	if info.isOpen then
		cellNum = #info.data		
	end
	return 620,cellNum * pointCell_height + normal_height
end

return SoldierRankView
