-- @Author: yanwei
-- @Date: 2021-02-25 14:55:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 14:55:03
-- 信物更换界面
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeChangeView = class('HeroBadgeChangeView', PopupBaseView, HeroBadgeItemBase)
local Utils = Drequire('game.formationTrain.utils.Utils')
function HeroBadgeChangeView:create(heroId)
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge2_face")
    local view = HeroBadgeChangeView.new()
    Drequire("game.hero.badge.HeroBadgeChangeView_ui"):create(view, 1)
    if view:initView(heroId) then
        return view
    end
end

function HeroBadgeChangeView:initView(heroId)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    self.control = HeroBadgeController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.badgeModel = self.control:getBadgeModel()
    self.m_badgeList = {}
    self.m_badgeWear = nil -- 已穿戴的信物
    self.m_heroId = heroId
    self.m_selects = {} --点开的uuid
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true})
    return true
end

function HeroBadgeChangeView:refreshView()
    -- 刷新界面
    if #self.m_badgeList>0 then
        local uuid = self.m_badgeList[1].uuid
        self.m_selects[uuid] = true
    end
    self:refreshTop()
    self:refreshBottom()
end

function HeroBadgeChangeView:refreshTop()
    -- 刷新上部分
    local isWear = self.m_badgeWear~=nil
    self.ui.m_nodeBadge:setVisible(isWear)
    self.ui.m_nodeUnwear:setVisible(not isWear)
    if self.m_badgeWear then
        self:setNormalPros({
            icon = self.ui.m_badgeIcon,
            name = self.ui.m_badgeName,
            star = self.ui.m_badgeStar,
            level = self.ui.m_badgeLevel,
            color = self.ui.m_badgeColor,
            hero = self.ui.m_nodeHero,
            belong = self.ui.m_nodeBelong,
            frameColor = self.ui.m_badgeFrame,
            colorEffect = self.ui.m_colorEffect
        }, self.m_badgeWear);
        local power = 0
        if PowerCtrl:getInstance():isOpenBadgePower() then
            power = self.control:getSingleHeroBadgeAllPower(self.m_badgeWear.attUpLevel, self.m_badgeWear.baseConfig.color, self.m_badgeWear.star, self.m_badgeWear.level)
            self.ui.m_lblPower:setString(CC_CMDITOA(power))
            self.ui.m_oldPower:setVisible(false)
            self.ui.m_nodePower:setVisible(true)
        else
            power = self.ui.m_badgeFight:setString(self.m_badgeWear.power)
            self.ui.m_oldPower:setVisible(true)
            self.ui.m_nodePower:setVisible(false)
        end
        
        self.ui.m_frameHead:setVisible(self.m_badgeWear.put ~= '0')
        --调整星级位置
        self:adjustStarPos(self.ui.m_badgeStar, self.m_badgeWear)
        local params = {pos = 0, space = 20, bg = true}
        local prosNode, height, prosData = self:createBadgePros(self.m_badgeWear, params)
        self.ui.m_badgePros:removeAllChildren()
        self.ui.m_badgePros:addChild(prosNode)
    end
end

function HeroBadgeChangeView:refreshBottom()
    -- 刷新下部分
    local isWear = self.m_badgeWear~=nil
    self.ui.m_btnUp:setEnabled(isWear)
    Utils.reloadData(self.m_tableView)
end

function HeroBadgeChangeView:cellSizeForTable(tab, idx)
    local badgeInfo = self.m_badgeList[idx+1]
    if self.m_selects[badgeInfo.uuid] then
        local activePros = self.badgeModel:getActiveBadgePros(badgeInfo)
        local space = 60
        return 640, 140+32*#activePros+space
    end
    return 640, 140
end

function HeroBadgeChangeView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.hero.badge.HeroBadgeChangeCell'):create(self.m_heroId)
    end
    cell:refreshCell(self.m_badgeList[idx+1], idx, self.m_selects)
    return cell
end

function HeroBadgeChangeView:numberOfCellsInTableView()
    return #self.m_badgeList
end

function HeroBadgeChangeView:tableCellTouched(tab, cell)
    -- 点击cell
    cell:cellTouched()
    Utils.reloadData(self.m_tableView)
end

function HeroBadgeChangeView:onClickDismount()
    -- 卸下
    if not self.m_badgeWear then
        return
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqPutOff(self.m_badgeWear.uuid)
end

function HeroBadgeChangeView:onClickMount()
    -- 镶嵌
    local view = Drequire('game.hero.badge.HeroBadgeMountView'):create(self.m_badgeWear)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeChangeView:onClickUp()
    -- 强化
    local view = Drequire('game.hero.badge.HeroBadgeUpView'):create(self.m_badgeWear)
    PopupViewController:addPopupInView(view)
end

function HeroBadgeChangeView:onClickFAQ()
    self.control:showGuideView()
end

function HeroBadgeChangeView:onPutOff(tbl)
    self.m_badgeWear = nil
    self:refreshView()
end

function HeroBadgeChangeView:onPutOn(tbl)
    local oldWear = self.m_badgeWear
    local badgeUuid = tbl.badgeUuid
    self.m_badgeWear = self.badgeModel:getHeroBadgeByUuid(badgeUuid)
    self:refreshView()

    -- 更换打点
    local logParams = {heroId = self.m_heroId}
    if oldWear then
        logParams.itemId = oldWear.itemId
        logParams.star = oldWear.star
        logParams.level = oldWear.level
    end
    if self.m_badgeWear then
        logParams.new_itemId = self.m_badgeWear.itemId
        logParams.new_star = self.m_badgeWear.star
        logParams.new_level = self.m_badgeWear.level
    end
    LogController:postEventLog(LOG_HEROBADGE_CHANGEPOS, logParams)
end

function HeroBadgeChangeView:onUpgradeAtt()
    -- 升级属性
    self:refreshView()
end

function HeroBadgeChangeView:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnPutOff, self.onPutOff, self)
    gNotifierCenter:listen(Events.HeroBadgeOnPutOn, self.onPutOn, self)
    gNotifierCenter:listen(Events.HeroBadgeUpgradeAtt, self.onUpgradeAtt, self)

    local badgeList, wearObj = self.badgeModel:getBadgeChangeList(self.m_heroId) -- 信物列表
    self.m_badgeList = badgeList
    self.m_badgeWear = wearObj -- 已穿戴的信物
    self:refreshView()

    local logParams = {heroId = self.m_heroId}
    if self.m_badgeWear then
        logParams.itemId = self.m_badgeWear.itemId
    end
    LogController:postEventLog(LOG_HEROBADGE_CLICKPOS, logParams)
end

function HeroBadgeChangeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeChangeView