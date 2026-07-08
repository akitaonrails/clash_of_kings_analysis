--[[
Description: 石中剑剑心升级界面
Author: HanXiaoQiang
Date: 2020-08-11 17:48:35
LastEditTime: 2020-09-14 11:37:51
LastEditors: HanXiaoQiang
--]]
local SwordOfKnightController = require('game.swordOfKnight.SwordOfKnightController')
local SOKSPartInfoView = class("SOKSPartInfoView",PopupBaseView)
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local SwordPartNode = Drequire("game.swordOfKnight.main.SwordPartIconS")

function SOKSPartInfoView:ctor(pos)
    self.m_pos = pos or 1
    self.control = SwordOfKnightController.getInstance()
    self.sokModel = self.control:getSOKModel()
    self.m_infos = self.sokModel:getWearListS()
    self.canUpgrade = false
    self.canUpdateMainView = false
    self.levelControl = require("game.knightActivity.knightLevel.KnightActLevelController"):getInstance()
    utils.getExtendClass( "Template_ui" ):create(self,"SOKSPartInfoView.ccbi",0,nil,true,
        {"onClickClose","onClickTipsBtn","onClickPurify","onClickActivity","onClickGetMethod1","onClickGetMethod2","onClickRight","onClickLeft"})
    self:initView()    
end

function SOKSPartInfoView:initView()
    self.ui.m_titleLabel:setString(getLang('52015001'))--52015001=骑士之剑
    self.ui.m_conditionName:setString(getLang('52015022'))-- 52015022=净化条件
    self.ui.m_nowProsName:setString(getLang('52015023'))-- 52015023=当前属性
    self.ui.m_nextProsName:setString(getLang('52015024'))-- 52015024=升级属性
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_purifyBtn, getLang('52015025'))--52015025=净化
    self.ui.m_tipsLbl:setString(getLang('52015027'))--52015027=每日前3次净化必暴击
    
    self.swordPartIcon = SwordPartNode.new(1)
    self.swordPartIcon:setCallBack(function (  )
        -- 点击回调
    end)
    self.ui.m_partIconNode:addChild(self.swordPartIcon)

    self:updateView()


end

function SOKSPartInfoView:createLabel(  )
    local label = CCLabel:create()
    label:setAnchorPoint(ccp(0, 0.5))
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    label:setSystemFontSize(20)
    label:setColor(cc.c3b(147, 147, 147))
    return label
end

function SOKSPartInfoView:addMetrailNode()
    -- 添加消耗道具
    local config = self.m_info.config
    local items = self.sokModel:parseBaseCost(config, self.m_info.purifyCount)
    self.costItems = items
    local enough = true
    for i,v in ipairs(items) do
        local itemId = v.itemId
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        self.ui['m_nodeIcon'..i]:removeAllChildren()
        CCCommonUtilsForLua:createGoodsIcon(tonumber(itemId), self.ui['m_nodeIcon'..i], cc.size(94, 94))
        self.ui['m_itemName'..i]:setString(toolInfo:call('getName'))
        local nowNum = toolInfo:call("getCNT")
        self.ui['m_itemNow'..i]:setString(nowNum)
        self.ui['m_itemTotal'..i]:setString('/'..v.num)
        local color = cc.c3b(255, 255, 255)
        if nowNum<v.num then
            enough = false
            color = cc.c3b(255, 0, 0)
        end
        self.ui['m_itemNow'..i]:setColor(color)
    end
    --添加条件
    local height = 0
    local need_knight = config.need_knight
    need_knight = string.split(need_knight, ';')
    local level = self.levelControl:getRankLevel()
    local subLevel = self.levelControl:getRankSubLevel()
    local levelCfg = self.levelControl:getXMLRankInfoByLevel(tonumber(need_knight[1]), tonumber(need_knight[2]))
    self.ui.m_conditionNode:removeAllChildren()
    for i = 1, 1 do
        local conditionLbl = self:createLabel()
        self.ui.m_conditionNode:addChild(conditionLbl)
        conditionLbl:setString(getLang(levelCfg.name).."+"..need_knight[2])
        conditionLbl:setPositionY(height)
        height = height-conditionLbl:getContentSize().height
        local color = cc.c3b(255, 255, 255)
        if level<tonumber(need_knight[1]) or (level==tonumber(need_knight[1])  and subLevel<tonumber(need_knight[2])) then
            enough = false
            color = cc.c3b(255, 0, 0)
        end
        conditionLbl:setColor(color)
    end
    self.canUpgrade = enough
end

function SOKSPartInfoView:addProsNode(  )
    -- 属性
    local config = self.m_info.config
    local height = 0
    self.ui.m_nowProsNode:removeAllChildren()
    local nowEffects = self.sokModel:getPartSKnightPros(config.pos)
    for i, v in ipairs(nowEffects) do
        local dialog = v.config.dialog_id
        local nowProsLbl = self:createLabel()
        self.ui.m_nowProsNode:addChild(nowProsLbl)
        nowProsLbl:setString(getLang(dialog)..self.sokModel:getValueByValueType(v.value, v.config.valuetype, v.config.sign))
        nowProsLbl:setPositionY(height)
        local posX = nowProsLbl:getContentSize().width+20
        if v.add > 0 then
            nowProsLbl = self:createLabel()
            self.ui.m_nowProsNode:addChild(nowProsLbl)
            nowProsLbl:setString(self.sokModel:getValueByValueType(v.add, v.config.valuetype, v.config.sign))
            nowProsLbl:setPositionY(height)
            nowProsLbl:setPositionX(posX)
            nowProsLbl:setColor(cc.c3b(0, 255, 0))
        end
        height = height-nowProsLbl:getContentSize().height
    end

    height = 0
    self.ui.m_nextProsNode:removeAllChildren()
    local level = (tonumber(config.level)+1)
    local nextKey = config.pos..'_'..level
    local nextConfig = self.sokModel:getPosLevelConfigByKey(nextKey)
    if not nextConfig then
        level = tonumber(config.level)
        self.canUpgrade = false
    end
    local nextEffects = self.sokModel:getPartSKnightPros(config.pos, level)
    for i,v in ipairs(nextEffects) do
        local dialog = v.config.dialog_id
        local nextProsLbl = self:createLabel()
        self.ui.m_nextProsNode:addChild(nextProsLbl)
        nextProsLbl:setString(getLang(dialog)..self.sokModel:getValueByValueType(v.value, v.config.valuetype, v.config.sign))
        nextProsLbl:setPositionY(height)
        local posX = nextProsLbl:getContentSize().width+20
        if v.add > 0 then
            nextProsLbl = self:createLabel()
            self.ui.m_nextProsNode:addChild(nextProsLbl)
            nextProsLbl:setString(self.sokModel:getValueByValueType(v.add, v.config.valuetype, v.config.sign))
            nextProsLbl:setPositionY(height)
            nextProsLbl:setPositionX(posX)
            nextProsLbl:setColor(cc.c3b(0, 255, 0))
        end
        height = height-nextProsLbl:getContentSize().height
    end
end

function SOKSPartInfoView:updateArrow(  )
    -- 刷新箭头
    self.ui.m_btnLeft:setVisible(self.m_pos>1)
    self.ui.m_btnRight:setVisible(self.m_pos<#self.m_infos)
end

function SOKSPartInfoView:updateActive(  )
    -- 刷新激活状态
    local active = self.m_info.active
    if active == '1' then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_activityBtn, getLang('52015028'))--52015028=激活中
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_activityBtn, getLang('52015026'))--52015026=激活
    end

end

function SOKSPartInfoView:updateView( ... )
    -- 刷新界面
    self.m_info = self.m_infos[self.m_pos]
    local config = self.m_info.config

    self:updateArrow()
    self.swordPartIcon:refresh(self.m_info)
    local process = tonumber(self.m_info.exp or 0)
    local target = tonumber(config.need_exp or 1)
    local nextKey = config.pos..'_'..(tonumber(config.level)+1)
    local nextConfig = self.sokModel:getPosLevelConfigByKey(nextKey)
    local txtProgress = CC_CMDITOA(process).."/"..CC_CMDITOA(target)
    if not nextConfig then
        --最大等级
        txtProgress = 'max'
        process = 1
        target = 1
    end
    self.ui.m_expTxt:setString(txtProgress)
    self.ui.m_expBar:setScaleX(process/target)
    --道具消耗
    self:addMetrailNode()
    --属性
    self:addProsNode()

    --激活
    self:updateActive()
end

function SOKSPartInfoView:onClickRight(  )
    -- 箭头
    self.m_pos = self.m_pos+1
    self:updateView()
end

function SOKSPartInfoView:onClickLeft(  )
    -- 箭头
    self.m_pos = self.m_pos-1
    self:updateView()
end

function SOKSPartInfoView:onClickGetMethod1( ... )
    -- 道具1来源
    local itemId = self.costItems[1].itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function SOKSPartInfoView:onClickGetMethod2( ... )
    -- 道具2来源
    local itemId = self.costItems[2].itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function SOKSPartInfoView:onClickClose()
    self:call("closeSelf")
end

function SOKSPartInfoView:onClickTipsBtn()
    --显示战斗力
    -- local params = {}
    -- params.title = getLang("108730")    --108730=说明
    -- params.info = getLang("52015020") --52015020=石中剑规则：\n1.石中剑等级由…
    -- local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    -- PopupViewController:addPopupView(view)
    local view = Drequire('game.swordOfKnight.common.SOKPowerView'):create(1, self.m_pos)
    PopupViewController:addPopupView(view)
end

--净化
function SOKSPartInfoView:onClickPurify()
    if not self.canUpgrade then
        --E100122=前置条件不满足
        LuaController:flyHint("", "", getLang('E100122'))
        -- return
    end
    local cmdManager = self.control:getSOKCmd()
    cmdManager:reqSLevelUp(self.m_info.pos)
end

--激活
function SOKSPartInfoView:onClickActivity()
    --判断激活上限
    if self.m_info.active == '0' and self.sokModel:checkActiveMax() then
        --52015029=激活条目已打上限
        LuaController:flyHint("", "", getLang('52015029'))
        return
    end
    local cmdManager = self.control:getSOKCmd()
    cmdManager:reqSActive(self.m_info.pos)
end

function SOKSPartInfoView:onLevelUp( tbl )
    -- 升级
    self.canUpdateMainView = true
    self:updateView()

    local crit = tbl.crit
    if crit == '1' then
        --101661=暴击
        LuaController:flyHint("", "", getLang('101661'))
    end
end

function SOKSPartInfoView:onActive( tbl )
    -- 激活
    self.canUpdateMainView = true
    self:updateView()
end

function SOKSPartInfoView:onEnter()
    gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKLevelUpS, self.onLevelUp, self)
    gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKActiveS, self.onActive, self)
end

function SOKSPartInfoView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.canUpdateMainView then
        gNotifierCenter:trigger(CONST_DATA.NOTIFI.UpdateMainView, 1)
    end
end

return SOKSPartInfoView
