-- @Author: yanwei
-- @Date: 2021-04-08 15:04:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-08 15:04:58
-- 奖池Cell
local HeroBadgeLuckyDrawCell = class('HeroBadgeLuckyDrawCell', cc.TableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

local DrawTimes = {
    Draw_1 = 1,
    Draw_10 = 10,
}
local GachaType = {
    Always = '1', --常驻
    TimeLimit = '2', -- 限时
    FREE = "3",--免费
}

function HeroBadgeLuckyDrawCell:create(heroId, isUpgrade)
    local cell = HeroBadgeLuckyDrawCell.new()
    CCBLoadFile('HeroBadgeLuckyDrawCell', cell)
    cell:initView(heroId, isUpgrade)
    return cell
end

function HeroBadgeLuckyDrawCell:setUpgrade(isUpgrade)
    self.m_nodeUpgrade:setVisible(isUpgrade)
    self.m_nodeBase:setVisible(not isUpgrade)
    CCCommonUtilsForLua:setButtonTitle(self.m_btnUpgrade, getLang('194007', 10))
end

function HeroBadgeLuckyDrawCell:initView(heroId, isUpgrade)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = HeroBadgeController:getInstance()
    self.configModel = self.control:getConfigModel()

    self.m_open = false --是否展开详情

    self.m_btnDesc:setSwallowsTouches(false)
    self.m_normalBtn:setSwallowsTouches(false)
    self.m_seniorBtn:setSwallowsTouches(false)

    self.m_lblCostN:setString(getLang('671773', DrawTimes.Draw_1))-- 671773=锻造{0}次
    self.m_lblCostS:setString(getLang('671773', DrawTimes.Draw_10))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnFree, getLang('671773', 10))

    self:setUpgrade(isUpgrade)
end

function HeroBadgeLuckyDrawCell:refreshCell(info, idx)
    self:setUpgrade(false)
    self.m_open = false
    self.m_info = info
    self.m_idx = idx
    
    self.m_gacha_item = self.m_info.baseConfig.gacha_item -- 消耗道具
    self.m_nodeItem:removeAllChildren()
    self.m_nodeIconS:removeAllChildren()
    self.m_nodeIconN:removeAllChildren()
  
    if  not string.isNilOrEmpty(self.m_gacha_item) then
        CCCommonUtilsForLua:createGoodsIcon(self.m_gacha_item, self.m_nodeItem, cc.size(50, 50))
        self.m_nodeItem:removeChildByTag(GOODS_BG_TAG)

        CCCommonUtilsForLua:createGoodsIcon(self.m_gacha_item, self.m_nodeIconS, cc.size(36, 36))
        self.m_nodeIconS:removeChildByTag(GOODS_BG_TAG)
        self.m_costS:setString(DrawTimes.Draw_10)

        CCCommonUtilsForLua:createGoodsIcon(self.m_gacha_item, self.m_nodeIconN, cc.size(36, 36))
        self.m_nodeIconN:removeChildByTag(GOODS_BG_TAG)
        self.m_costN:setString(DrawTimes.Draw_1)
    end
    self:updateNumber()
    
    self:updateItem(super_star)

    --背景
    local imgPath = self.m_info.baseConfig.bg
    if string.isNilOrEmpty(imgPath) then
        imgPath = 'hushenfu_forge_1'
    end
    self.m_bg:setSpriteFrame(CCLoadSprite:loadResource(imgPath..'.png'))

    -- 类型
    local gacha_type = self.m_info.baseConfig.gacha_type
    self.m_nodeTime:setVisible(gacha_type == GachaType.TimeLimit) --1常驻2限时
    
    --类型3 免费
    self.m_nodeNormal:setVisible(gacha_type ~= GachaType.FREE)
    self.m_nodeSenior:setVisible(gacha_type ~= GachaType.FREE)
    self.m_btnFree:setVisible(gacha_type == GachaType.FREE)
    self.m_nodeTen:setVisible(gacha_type ~= GachaType.FREE)
    
end

function HeroBadgeLuckyDrawCell:updateItem()
    -- 大奖展示
    -- 描述
    local promo_dialog = self.m_info.baseConfig.promo_dialog
    if string.isNilOrEmpty(promo_dialog) then
        self.m_lblDesc:setString('')
    end
    self.m_lblDesc:setString(self.control:parseDialog(promo_dialog))

    if promo_dialog == "671817" then
        LuaScriptGuideController:getInstance():addUI("AmuletMain_INF_1", self.m_normalBtn)
    end

    --奖励
    local super_star = self.m_info.baseConfig.super_star -- 主打道具
    if string.isNilOrEmpty(super_star) then
        self.m_superNode:setVisible(false)
        return
    end
    self.m_superNode:setVisible(true)
    local children = self.m_superNode:getChildren()
    super_star = string.split(super_star, ';')
    local maxLen = math.max(#children, #super_star)
    if self.m_info.baseConfig.gacha_type == GachaType.FREE then
        --道具
        self:updateItem3(super_star)
        return
    end
    self.m_superNode:removeAllChildren()
    children = {}
    for i = 1, maxLen do
        local child = children[i]
        local data = super_star[i]
        if data then
            if not child then
                child = Drequire('game.hero.badge.HeroBadgeLuckyDrawItem'):create()
                self.m_superNode:addChild(child)
            end
            local size = child:getContentSize()
            child:setVisible(true)
            child:setPositionX((i-1)*(size.width+10))
            if not child.refreshItem then
                local a = 1
            end
            child:refreshItem(data, self.m_nodeWindow, self.m_info)
        elseif child then
            child:setVisible(false)
        end
    end
end
function HeroBadgeLuckyDrawCell:updateItem3(super_star)
    self.m_superNode:removeAllChildren()
    local size = 60
    for i,itemId in ipairs(super_star) do
        local goods_icon = utils.makeGoodsIcon(itemId,nil,nil,{"icon_kuang.png",
        size ,1,{cc.c3b(100, 116, 158),14} })
        self.m_superNode:addChild(goods_icon)
        goods_icon:setPosition(ccp(size /2 + size*( i - 1),size/2))
    end
end
function HeroBadgeLuckyDrawCell:updateFrame(dt)
    if self.m_nodeUpgrade:isVisible() then
        return
    end
    local gacha_type = self.m_info.baseConfig.gacha_type
    if gacha_type == GachaType.TimeLimit then
        -- 倒计时
        local endTime = tonumber(self.m_info.endTime)/1000
        local nowTime = getTimeStamp()
        local leftTime = endTime-nowTime
        leftTime = math.max(leftTime, 0)
        self.m_lblLeftTime:setString(getLang("105805", format_time(leftTime)))
    end
end

function HeroBadgeLuckyDrawCell:refreshDesc()
    local descSize = cc.size(500, 50)
    if self.m_open then
        descSize.height = 200
    end
    self.m_bgDesc:setPreferredSize(descSize)
    self.m_lblDesc:setPosition(cc.p(descSize.width/2, descSize.height-10))
    self.m_lblDesc:setDimensions(descSize.width, 0)
    self.m_btnDesc:setPreferredSize(descSize)
end

function HeroBadgeLuckyDrawCell:clickDraw(num)
    -- 抽卡
    -- 跨服
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
        return
    end
    -- 判断道具数量
    if not string.isNilOrEmpty(self.m_gacha_item) then
        local nums = Utils.getItemNum(self.m_gacha_item)
        if num>nums then
            -- 道具不足
            LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
            return
        end
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqDraw(self.m_info.gachaPanelId, num)
end
function HeroBadgeLuckyDrawCell:onClickInfo()
    -- 概率
    local view = Drequire('game.hero.badge.HeroBadgeLuckyDrawRate'):create(self.m_info)
    PopupViewController:addPopupView(view)
    
    LogController:postEventLog(LOG_HEROBADGE_CLICKPANELRule, {panelId = self.m_info.gachaPanelId})
end

function HeroBadgeLuckyDrawCell:onClickDesc()
    self.m_open = not self.m_open
    self:refreshDesc()
end

function HeroBadgeLuckyDrawCell:onClickBtnNormal()
    self:clickDraw(DrawTimes.Draw_1)
end

function HeroBadgeLuckyDrawCell:onClickBtnSenior()
    self:clickDraw(DrawTimes.Draw_10)
end

function HeroBadgeLuckyDrawCell:onClickGet()
    -- 获取来源
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_gacha_item)
	if view then
		PopupViewController:call("addPopupView", view)
    end

end

function HeroBadgeLuckyDrawCell:updateNumber()
    if string.isNilOrEmpty(self.m_gacha_item) then
        return
    end
    local nums = Utils.getItemNum(self.m_gacha_item)
    self.m_lblItem:setString(nums)
end

function HeroBadgeLuckyDrawCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateFrame(dt) end, 1, false)
    self:updateFrame(0)
    registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
end

function HeroBadgeLuckyDrawCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function HeroBadgeLuckyDrawCell:onClickAdvance()
    local view = Drequire('game.hero.badge.HeroBadgeAdvanceView'):create()
    PopupViewController:addPopupInView(view)
end

return HeroBadgeLuckyDrawCell