--@Description: 回流任务列表界面,与进阶任务公用一个ccb文件:InviteFriendsMissionView
--@Author: HanXiaoQiang
--@Date: 2020-04-26 14:39:03
--@LastEditTime: 2020-04-26 14:39:13
--@LastEditors: HanXiaoQiang

local InviteJuniorMissionView = class("InviteJuniorMissionView",cc.Layer)

function InviteJuniorMissionView:create( viewSize )
    local view = InviteJuniorMissionView.new()    
    CCLoadSprite:call("loadDynamicResourceByName", CALL_FRIENDS_V2_RES.MAIN)
    utils.getExtendClass( "Template_ui" ):create(view,"InviteFriendsMissionView.ccbi",0,viewSize,true,{"onClickJumpBtn"})        
    if view:initView(viewSize) then
        return view
    end
end

function InviteJuniorMissionView:initView( viewSize )
    self.controller = require("game.callFriends_v2.inviteMission.InviteJuniorMissionController"):getInstance()
    local frame = CCLoadSprite:call("getSF",self.controller:getBanner())
    if frame then
        local spr = CCLoadSprite:createSprite(self.controller:getBanner())
        self.ui.m_adSpriteNode:addChild(spr)
    else
        --备用图
        CCLoadSprite:call("doResourceByCommonIndex", 310, true)
        local spr = CCLoadSprite:createSprite("vs_bg.png")
        spr:setScaleY(1.6)
        self.ui.m_adSpriteNode:addChild(spr)
    end    
    self.ui.m_tipsLabel:setString(getLang("45005635"))
    self.ui.m_timeTitle:setString(getLang("140485"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_jumpBtn, getLang("45005631"))    
    self.controller:reqData()    

    return true
end

function InviteJuniorMissionView:onEnter( )
    registerScriptObserver(self,self.refreshView,INVITE_JUNIOR_MISSION_NOTIFI.UPDATE_VIEW)
    registerScriptObserver(self,self.finishTask,"msg.commonTaskView.finish")
    if nil ~= self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function InviteJuniorMissionView:onExit( )
    unregisterScriptObserver(self,INVITE_JUNIOR_MISSION_NOTIFI.UPDATE_VIEW)
    unregisterScriptObserver(self,"msg.commonTaskView.finish")
    if nil ~= self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function InviteJuniorMissionView:update(dt)
    local lessTime = self.controller:getTaskEndTime()/1000 - getTimeStamp()
    if lessTime <= 0 then
        if nil ~= self.m_entryId then
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
            self.m_entryId = nil
        end
    else
        self.ui.m_timeTxt:setString(CC_SECTOA(lessTime))
    end
end

function InviteJuniorMissionView:refreshView( )    
    self:addTaskNode()
end

--创建任务列表
function InviteJuniorMissionView:addTaskNode( )
    local nodeSize = self.ui.m_listNode:getContentSize()
    self.m_taskData = {}
    local taskArr = self.controller:getTaskData()
    self.m_taskData.commandName = JUNIOR_MISSION_COMMAND.GET_REWARD
    self.m_taskData.taskIdParamName = "id"
    self.m_taskData.taskArr = taskArr
    self.m_taskData.taskXMLName = "new_lucky_return_task"
    self.m_taskData.taskThemeName = "new_lucky_return_theme"
    

    self.layer = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskView"):create(nodeSize,self.m_taskData,1)
    if self.layer then
        self.ui.m_listNode:removeChildByTag(25)    
        self.ui.m_listNode:addChild(self.layer)
        self.layer:setTag(25)
    end
end

function InviteJuniorMissionView:finishTask(dict)
    local tbl = dictToLuaTable(dict)
    local taskId = tbl.taskId
    local state = tbl.state
    for k,v in pairs(self.controller:getTaskData()) do
        if v.taskId == taskId then
            v.state = 1
        end
    end
    self.controller:notifyUpdateRedNum()
end

function InviteJuniorMissionView:onClickJumpBtn( )
    local view = Drequire("game.callFriends_v2.shop.CallFriendsShopView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end    
end


return InviteJuniorMissionView

