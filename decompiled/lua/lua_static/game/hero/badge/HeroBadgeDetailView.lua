-- @Author: yanwei
-- @Date: 2021-04-02 15:21:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-02 15:21:16
-- 信物详情界面
local ItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeDetailView = class('HeroBadgeDetailView', PopupBaseView, ItemBase)

local ButtonPosConfig = {
    {cc.p(0, 55)},
    {cc.p(-150, 55), cc.p(150, 55)},
    {cc.p(-200, 55), cc.p(0, 55), cc.p(200, 55)}
}

function HeroBadgeDetailView:create(badgeObj)
    local view = HeroBadgeDetailView.new()
    Drequire("game.hero.badge.HeroBadgeDetailView_ui"):create(view, 5)
    if view:initView(badgeObj) then
        return view
    end
end

function HeroBadgeDetailView:initView(badgeObj)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_nodeBottom:setPositionY(self.ui.m_nodeBottom:getPositionY()+Cocos_iPhoneXBottomSpace)
	end
    self.control = HeroBadgeController:getInstance()
    self.m_badgeObj = badgeObj
    self.m_operateBadge = false --是否修改过信物
    self.configModel = self.control:getConfigModel()
    self.ui.m_nodeArrow:setVisible(false)

    LuaScriptGuideController:getInstance():addUI("AmuletData_INF_1", self.ui.m_btnUp)
    LuaScriptGuideController:getInstance():addUI("AmuletData_INF_2", self.ui.m_btnBreak)

    return true
end

function HeroBadgeDetailView:initPros()
    self:updateBtnState()
    -- 属性
    self:setNormalPros({
        icon = self.ui.m_badgeIcon,
        name = self.ui.m_badgeName,
        star = self.ui.m_badgeStar,
        level = self.ui.m_badgeLevel,
        color = self.ui.m_badgeColor,
        hero = self.ui.m_nodeHero,
        lock = self.ui.m_badgeLock,
        belong = self.ui.m_nodeBelong,
        frameColor = self.ui.m_badgeFrame,
        colorEffect = self.ui.m_colorEffect,
    }, self.m_badgeObj);

    local power = 0
    if PowerCtrl:getInstance():isOpenBadgePower() then
        power = self.control:getSingleHeroBadgeAllPower(self.m_badgeObj.attUpLevel, self.m_badgeObj.baseConfig.color, self.m_badgeObj.star, self.m_badgeObj.level)
        self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.ui.m_oldPower:setVisible(false)
        self.ui.m_nodePower:setVisible(true)
    else
        power = self.ui.m_badgeFight:setString(self.m_badgeObj.power)
        self.ui.m_oldPower:setVisible(true)
        self.ui.m_nodePower:setVisible(false)
    end
    
    self.ui.m_frameHead:setVisible(self.m_badgeObj.put ~= '0')
    --调整星级位置
    self:adjustStarPos(self.ui.m_badgeStar, self.m_badgeObj)
    -- 属性
    local params = {pos = 0, space = 34, bg = true}
    local prosNode, height, prosData = self:createBadgePros(self.m_badgeObj, params)
    self.ui.m_badgePros:removeAllChildren()
    self.ui.m_badgePros:addChild(prosNode)
end

function HeroBadgeDetailView:showArrow( dataList)
    self.m_dataList = dataList
    self.m_idx = 1
    for i,v in ipairs(dataList) do
        if self.m_badgeObj.uuid == v.uuid then
            self.m_idx = i
            break
        end
    end
    self.ui.m_nodeArrow:setVisible(true)
    local arrowAction = function ()
        return cc.RepeatForever:create(
            cc.Sequence:create(
                cc.FadeOut:create(0.5), 
                cc.DelayTime:create(0.3), 
                cc.FadeIn:create(0.5),
                cc.DelayTime:create(0.3)
            )
        )
    end
    self.ui.m_sprLeft:runAction(arrowAction())
    self.ui.m_sprRight:runAction(arrowAction())
    self:checkArrow()
end

function HeroBadgeDetailView:checkArrow( flush )
	-- 点击后的判断
	self.ui.m_btnRight:setVisible(self.m_idx<#self.m_dataList)
	self.ui.m_btnLeft:setVisible(self.m_idx>1)
	if flush then
		self.m_badgeObj = self.m_dataList[self.m_idx]
		self:initPros()
	end
end

function HeroBadgeDetailView:updateBtnState()
    -- 刷新按钮的状态
    local put = self.m_badgeObj.put
    self.ui.m_btnDismount:setEnabled(put ~= '0')
end

function HeroBadgeDetailView:setBtnVisible(visible)
    self.ui.m_nodeBtn:setVisible(visible)
end

function HeroBadgeDetailView:onClickRight()
    self.m_idx = self.m_idx+1
    self:checkArrow(true)
end

function HeroBadgeDetailView:onClickLeft()
    self.m_idx = self.m_idx-1
    self:checkArrow(true)
end

function HeroBadgeDetailView:onClickBreak()
    -- 分解
    local lock = self.m_badgeObj.lock
    local put = self.m_badgeObj.put
    if put ~= '0' then
		-- 671770=请先卸下护身符后，再进行分解操作
		LuaController:flyHint("", "", getLang('671770'))
		return
	elseif tonumber(lock) == 1 then
		--671769=请先解锁护身符后，再进行分解操作
		LuaController:flyHint("", "", getLang('671769'))
		return
	end 
    if self.m_badgeObj.baseConfig.exp_item_1 then
        self:popConfirmView()
    else
        local name = self.m_badgeObj.baseConfig.name
        YesNoDialog:show(getLang('671803', getLang(name)), function ( ... )
        -- 671803=是否确定分解{0}？，此护身符分解后将永久消失。分解之后将返还全部升级材料。
        local cmd = self.control:getCmdManager()
            cmd:reqBreak({self.m_badgeObj.uuid})  
        end)  
    end
end
function HeroBadgeDetailView:getBreakReturnExp()
    local color = self.m_badgeObj.baseConfig.color
    local star = self.m_badgeObj.star
    local level = self.m_badgeObj.level
    local getExp =  self.configModel:getUpGetExp(color, star, level)
    --返还比例 = 该护身符自身基础经验值 + （已获得经验*返还比例）
  
    local returnExp =  tonumber(self.m_badgeObj.baseConfig.base_exp) + 
                      getExp * tonumber(self.m_badgeObj.baseConfig.exp_exchange)/1000
    return math.ceil(returnExp)
end
function HeroBadgeDetailView:popConfirmView()
    local num = self:getBreakReturnExp()
    local itemData = {type = 0,itemId = self.m_badgeObj.baseConfig.exp_item_1,num = num}
    local name = self.m_badgeObj.baseConfig.name
     -- 671803=是否确定分解{0}？，此护身符分解后将永久消失。分解之后将返还全部升级材料。
    local data = {descText = getLang('671803', getLang(name)),itemData = itemData,btnCallBack= function ()
        local cmd = self.control:getCmdManager()
        cmd:reqBreak({self.m_badgeObj.uuid})
    end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"HeroBadgeTipView.ccbi")
    PopupViewController:call("addPopupView", view)
end
function HeroBadgeDetailView:onClickUp()
    -- 强化
    -- self:call('closeSelf')
    local view = Drequire('game.hero.badge.HeroBadgeUpView'):create(self.m_badgeObj)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeDetailView:onClickDismount()
    -- 卸下
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqPutOff(self.m_badgeObj.uuid)
end

function HeroBadgeDetailView:onClickLock()
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqLock(self.m_badgeObj.uuid)
end

function HeroBadgeDetailView:onClickClose()
    if self.m_operateBadge then
        gNotifierCenter:trigger(Events.HeroBadgeOperateBadge)
    end
    -- 当前页面即支持popupview又支持popupinview
    local isIn = self:call('getInFlag')
    if isIn then
        PopupViewController:call("goBackPopupView")
    else
        self:call('closeSelf')
    end
end

function HeroBadgeDetailView:onBreak(tbl)
    -- 分解 
    self.m_operateBadge = true
    self:onClickClose()
end

function HeroBadgeDetailView:onLock(tbl)
    -- 锁定/解锁
    self.m_operateBadge = true
    self:setBadgeLock(self.ui.m_badgeLock, self.m_badgeObj.lock)
end

function HeroBadgeDetailView:onPutOff(tbl)
    -- 卸下
    self.m_operateBadge = true
    self:initPros()
end

function HeroBadgeDetailView:onUpgradeAtt()
    -- 升级属性
    self:initPros()
end

function HeroBadgeDetailView:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnBreak, self.onBreak, self)
    gNotifierCenter:listen(Events.HeroBadgeOnLock, self.onLock, self)
    gNotifierCenter:listen(Events.HeroBadgeOnPutOff, self.onPutOff, self)
    gNotifierCenter:listen(Events.HeroBadgeUpgradeAtt, self.onUpgradeAtt, self)

    self:initPros()
end

function HeroBadgeDetailView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeDetailView