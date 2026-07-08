
local KingReturnMissionCell = class("KingReturnMissionCell",
    function ()
        return cc.Layer:create()
    end
)
KingReturnMissionCell.__index = KingReturnMissionCell
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 90
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function KingReturnMissionCell:create (idx)
    local ret = KingReturnMissionCell.new()
    Drequire("game.activity.toNewServer.KingReturnMissionCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

function KingReturnMissionCell:ctor ()
    self.ctl = ToNewServerController.getInstance()
    self.missionCtl = self.ctl.missionCtl
end



function KingReturnMissionCell:onEnter ()
    -- registerScriptObserver(self, self.onFinished, "got_mission_bonus")    
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.info.rewardId and self.info.rewardId  == rewardId then
            self:setReward()
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    
end

function KingReturnMissionCell:onExit ()
    -- unregisterScriptObserver(self, "got_mission_bonus")
    if self.m_entryId ~= nil then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnMissionCell:updateTime( dt )
    local now = getTimeStamp()
    if now <= self.info.endTime then
        if self.info.type == "dayTime" then
            self.ui.m_timeLabel:setString(getLang("4249656",CC_SECTOA(self.info.endTime-now)))
        elseif self.info.type == "weekTime" then
            self.ui.m_timeLabel:setString(getLang("4249657",CC_SECTOA(self.info.endTime-now)))
        end
    else
        ToNewServerController.getInstance():getMissionData() --刷新
    end
end

function KingReturnMissionCell:refreshCell (info, idx)
    -- dump(info, 'KingReturnMissionCell:refreshCell ' .. idx)
    self.info = info
    self.m_missionType = self.info.missionType or "return_mission"
    if self.info.type == "dayTime" or self.info.type == "weekTime" then 
        self.ui.m_lineNode:setVisible(true)
        self.ui.m_mainNode:setVisible(false)
        local now = getTimeStamp()
        if now <= self.info.endTime then
            if self.info.type == "dayTime" then
                self.ui.m_timeLabel:setString(getLang("4249656",CC_SECTOA(self.info.endTime-now)))
            elseif self.info.type == "weekTime" then
                self.ui.m_timeLabel:setString(getLang("4249657",CC_SECTOA(self.info.endTime-now))) 
            end
        else
            ToNewServerController.getInstance():getMissionData()
        end
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)

        return
    else
        self.ui.m_lineNode:setVisible(false)
        self.ui.m_mainNode:setVisible(true)
    end
    self.m_isFriendMission = false
    if self.info.m_missionType  == "friend_mission" then 
        self.m_isFriendMission = true
    end
    
    self:setReward()
    if self.m_isFriendMission then
        self.m_target_num = self.info.targetNum
        local task_desc = self.info.taskDialog
        if self.info.gold_param then 
            local price = LuaController:call("getDollarString", "", self.info.gold_param)
            self.ui.m_labelTitle:setString(getLang(task_desc, price ,self.m_target_num))
        else
            self.ui.m_labelTitle:setString(getLang(task_desc, self.m_target_num))
        end
        self.ui.m_countLabel:setString('(' .. tostring(math.min(tonumber(self.info.num), tonumber(self.m_target_num))) .. '/' .. self.m_target_num .. ')')
    else
        self.m_target_num = CCCommonUtilsForLua:getPropById(self.info.taskId, "target_num")
        local task_desc = CCCommonUtilsForLua:getPropById(self.info.taskId, "task_desc")
        if self.info.gold_param then 
            local price = LuaController:call("getDollarString", "", self.info.gold_param)
            self.ui.m_labelTitle:setString(getLang(task_desc, price ,self.m_target_num))
        else
            self.ui.m_labelTitle:setString(getLang(task_desc, self.m_target_num))
        end
        self.ui.m_countLabel:setString('(' .. tostring(math.min(tonumber(self.info.num), tonumber(self.m_target_num))) .. '/' .. self.m_target_num .. ')')
    end
    self:refreshButton()
end

function KingReturnMissionCell:refreshButton ()
    self.ui.m_getButton:setEnabled(false)
    self.ui.m_getButton:setVisible(false)
    self.ui.m_gotoBtn:setVisible(false)

    if tostring(self.info.state) == "2" then
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_getButton:setVisible(true)
        self.ui.m_gotoBtn:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164236')) --已领取
    elseif tostring(self.info.state) == "1" then
        self.ui.m_getButton:setEnabled(true)
        self.ui.m_getButton:setVisible(true)
        self.ui.m_gotoBtn:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164234')) --领取
    elseif tostring(self.info.state) == "0" then 
        self.ui.m_getButton:setVisible(false)
        self.ui.m_gotoBtn:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("106228")) --前往
    end
end

function KingReturnMissionCell:refreshRewardList ()
    -- local itemId = ToNewServerController.getInstance().itemId
    -- local color = CCCommonUtilsForLua:call("getPropByIdGroup","goods", tostring(itemId), "color")
    -- local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color)))
    -- CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
    -- self.ui.m_iconNode:addChild(iconBg)
    -- local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    -- local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    -- CCCommonUtilsForLua:setSpriteMaxSize(icon, 90, true)
    -- self.ui.m_iconNode:addChild(icon)

    -- local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    -- bg:setContentSize(cc.size(100, 24))
    -- bg:setPositionY(14-iconCellWidth*0.5)
    -- self.ui.m_iconNode:addChild(bg)

    -- local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    -- numLabel:setColor(cc.c3b(254, 255, 217))
    -- numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    -- numLabel:setAnchorPoint(cc.p(1, 0.5))
    -- numLabel:setString(CCCommonUtilsForLua:getPropById(self.info.taskId, "item_num"))
    -- self.ui.m_iconNode:addChild(numLabel)
    
end


function KingReturnMissionCell:initOffset ()
    -- self.bg1Size = self.ui.m_bg1:getContentSize()
    -- self.namePosY = self.ui.m_labelTitle:getPositionY()
    -- self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function KingReturnMissionCell:setReward( )
    local reward = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listTableView", rewardData)
    end
end

function KingReturnMissionCell:onGetButtonClick ()
    self.ui.m_getButton:setEnabled(false)
    if self.info.state == 1 then
        self.info.state = 2
        self.missionCtl.tipsNum = self.missionCtl.tipsNum - 1
        CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164236')) --已领取
    ToNewServerController.getInstance():getMissionBonus(self.info.taskId, false)    
end

function KingReturnMissionCell:onGotoButtonClick()
    local goType = tonumber(CCCommonUtilsForLua:call("getPropById",self.info.taskId,"task_go_type"))
    local goItemId = (CCCommonUtilsForLua:call("getPropById",self.info.taskId,"task_go"))
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
end
return KingReturnMissionCell

