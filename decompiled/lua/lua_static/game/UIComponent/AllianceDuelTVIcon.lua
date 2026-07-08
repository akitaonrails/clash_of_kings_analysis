-- 联盟对决TV ICON
local AllianceDuelTVIcon = class("AllianceDuelTVIcon", 
    function() return cc.Node:create() end
    )
local ccWhite = cc.c3b(155,150,146)
local ccOrange = cc.c3b(255,150,0)
local ccGreen = cc.c3b(93,207,0)

function AllianceDuelTVIcon.create(nodeSize, contentSize)
    -- dump("AllianceDuelTVIcon.create-----------")
    local view = AllianceDuelTVIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function AllianceDuelTVIcon:initView(nodeSize, contentSize)  --view初始化函数
    -- dump("AllianceDuelTVIcon.initView-----------")
    self.beOpen = CCCommonUtilsForLua:isFunOpenByKey("alliance_duel") and CCCommonUtilsForLua:isFunOpenByKey("alliance_duel_tv") 
    if not self:checkToAddView() then
        return false
    end

    CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_face")
    self:setContentSize(nodeSize)
    -- 背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.8)
    bg:setZOrder(-1000)

    --头像
    self.m_icon = getSafeSprite("icon_alliance_duel_tv.png", "dragonBattleBtn.png")
    self.m_icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    self.m_icon:setScale(0.6)
    self:addChild(self.m_icon)
    self.m_icon:setZOrder(-999)

    self:addChild(bg)
    self.m_scendId = SceneController:call("getCurrentSceneId")
    self:updateView()
    return true
end

-- function AllianceDuelTVIcon:onEnter()
--     if self.timerId then
--         XEvtTimer:cancelTimer(self.timerId)
--         self.timerId = nil
--     end
--     self.timerId = XEvtTimer:intervalTimer(0.5, function()
--         self:refreshTimeCounter()
--     end)
-- end

-- function AllianceDuelTVIcon:onExit()
--     if self.timerId then
--         XEvtTimer:cancelTimer(self.timerId)
--         self.timerId = nil
--     end
-- end

function AllianceDuelTVIcon:onSceneChanged(scendId)
    self.m_scendId = scendId
    self:updateView()
end
function AllianceDuelTVIcon:updateView()
    self:setVisible(false)
    if self.m_scendId == SCENE_ID_MAIN then
        if self:checkToAddView() then
            self:setVisible(true)
        end
    end
end
-- function AllianceDuelTVIcon:refreshTimeCounter()
--     if not self:checkToAddView() then
--         self:setVisible(false)
--     else
--         self:setVisible(true)
--     end
-- end

function AllianceDuelTVIcon:touchEvent()
    -- Dprint("AllianceDuelTVIcon:touchEvent")

    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    CCUserDefault:sharedUserDefault():setIntegerForKey("AllianceDuelTVIconTouch", tomorrowTime)
    CCUserDefault:sharedUserDefault():flush()
    self:setVisible(false)

    local adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	adCtrl:requestInfoData(2)
end

function AllianceDuelTVIcon:checkToAddView()
    if not self.beOpen then
        return false
    end

    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    local oldTime = CCUserDefault:sharedUserDefault():getIntegerForKey("AllianceDuelTVIconTouch", 0)
    if (oldTime == tomorrowTime) then
        return false
    end
    return true
end

return AllianceDuelTVIcon
