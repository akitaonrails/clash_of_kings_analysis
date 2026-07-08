--[[ 
    流亡者之塔--首页
 ]]
local ReviveOpenView = class("ReviveOpenView", function() return PopupBaseView:create() end)
ReviveOpenView.__index = ReviveOpenView

local ReviveController = require("game.revive2.ReviveController").getInstance()

function ReviveOpenView:create(params)
    local view = ReviveOpenView.new()
	Drequire("game.revive2.ReviveOpenView_ui"):create(view, 1)

	if view:initView(params) == false then
		return nil
	end
  	return view
end

function ReviveOpenView:initView(params)
    if FunOpenController:isUnlock("fun_exileTower", true) == false then
        return false
    end
    
    Dprint("ReviveOpenView:initView")
	CCLoadSprite:call("loadDynamicResourceByName", "Revive2_face")

    -- 蜡烛粒子动画
    local _rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle"
    for i=1,6 do
        local tmpName = "m_parnode" .. tostring(i)
        if self.ui[tmpName] then
            local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_2")
            if particle then
                self.ui[tmpName]:addChild(particle)
            end
        end
    end
    if self.ui.m_parnode3 then
        local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_1")
        if particle then
            self.ui.m_parnode3:addChild(particle)
        end
    end
    if self.ui.m_parnode6 then
        local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_1")
        if particle then
            self.ui.m_parnode6:addChild(particle)
        end
    end
    if self.ui.m_parnode7 then
        for i=0,2 do
            local particle = ParticleController:call("createParticleForLua", _rootPath .. "/CrossServerRelive_" .. i)
            if particle then
                self.ui.m_parnode7:addChild(particle)
                particle:setPosition(0,0)
            end
        end
    end   

    -- 是否开启购买蜡烛
    self.ui.m_nodeBuy:setVisible(CCCommonUtilsForLua:isFunOpenByKey("candle_package"))

    -- 设置底部
    local viewSize = self.ui.m_nodeList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeBottom:removeFromParent()
    scrollView:addChild(self.ui.m_nodeBottom)
    local contentSize = self.ui.m_nodeBottom:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height))
    self.ui.m_nodeList:addChild(scrollView)

    self.ui.m_btnIn:setEnabled(false)

    self.ui.m_btnViewSolders:setVisible(false)
    -- 请求数据
    ReviveController:reqInfo()
    return true
end

function ReviveOpenView:onEnter( )
    registerScriptObserver(self, self.refreshView, "ReviveOpenView:refreshView")
	registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
    
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)

    self:refreshView()
end

function ReviveOpenView:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end

    unregisterScriptObserver(self, "ReviveOpenView:refreshView")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function ReviveOpenView:refreshView()
    Dprint("ReviveOpenView:refreshView")
    local isInSelf = GlobalData:comFunc("getPlayerInfo",0):comFunc("isInSelfServer",0):getValue()
    if isInSelf == false then
        return
    end
    -- 蜡烛数量
    self.ui.m_labelGoods:setString(ReviveController:getPropCount())

    if ReviveController:isOpen() then
        local _count = 0
        for k,v in pairs(ReviveController:getPersonalData("userCemeteryRemain") or {}) do
            _count = _count + (tonumber(v) or 0)
            if _count > 0 then
                break
            end
        end
        if _count == 0 then
            for k,v in pairs(ReviveController:getPersonalData("kingdomCemeteryRemain") or {}) do
                _count = _count + (tonumber(v) or 0)
                if _count > 0 then
                    break
                end
            end
        end
        if _count == 0 then
            self.ui.m_labelDes2:setString(getLang("550021"))    --550021=领主大人，王国内没有您的流亡者，快去战斗吧！
        else
            self.ui.m_labelDes2:setString(getLang("550022"))    --550022=召回仪式已经开启，快去捐献蜡烛复活士兵吧！
        end
    end
end

function ReviveOpenView:update(dt)
    local curTime = getTimeStamp()
    local endTime = ReviveController:getCD("beforOpen", 0)

    if curTime < endTime then
        self.ui.m_btnIn:setEnabled(false)
        self.ui.m_labelTime:setString(getLang("550009", CC_SECTOA(endTime - curTime))) --550009 —— 召回仪式将于{0}后开启
    else
        local _reviveTime = ReviveController:getActivity("et", 0)
        -- 召回结束倒计时
        if _reviveTime > curTime then
            -- 145046=召回仪式将于{0}后结束
            self.ui.m_labelTime:setString(getLang("145046", format_time(_reviveTime - curTime)))
        end

        self.ui.m_btnIn:setEnabled(true)
        self:refreshView()
    end
end

-- 点击FAQ
function ReviveOpenView:onClickBtnFaq()
    Dprint("ReviveOpenView:onClickBtnFaq")
    LuaController:call("showFAQ","45228")
end

-- 点击购买道具
function ReviveOpenView:onClickBuyGoods()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("200066")
    PopupViewController:call("addPopupView", view)
end

-- 点击打开待召回的士兵
function ReviveOpenView:onClickReviveSoldiers()
    local view = Drequire("game.revive2.ReviveViewSoldiers"):create()
    PopupViewController:addPopupView(view)
end

-- 查看召回士兵历史记录
function ReviveOpenView:onClickReviveRecords()
    local view = Drequire("game.revive2.ReviveViewHistorySoldiers"):create()
    PopupViewController:call("addPopupInView", view)
end

-- 点击进入大厅
function ReviveOpenView:onClickGoHall()
    local ReviveView = Drequire("game.revive2.ReviveView"):create()
    if ReviveView then
        PopupViewController:addPopupInView(ReviveView)
    end
end

return ReviveOpenView