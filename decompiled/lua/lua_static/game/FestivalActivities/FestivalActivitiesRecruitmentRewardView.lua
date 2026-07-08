
local FestivalActivitiesRecruitmentRewardView = class("FestivalActivitiesRecruitmentRewardView",
    function()
        return PopupBaseView:create()
    end
)
FestivalActivitiesRecruitmentRewardView.__index = FestivalActivitiesRecruitmentRewardView

--获得界面信息
local FestivalActivitiesRecruitRewardCmd = class("FestivalActivitiesRecruitRewardCmd", LuaCommandBase)
function FestivalActivitiesRecruitRewardCmd.create(activityId, uid)
    MyPrint("FestivalActivitiesRecruitRewardCmd.create")
    local ret = FestivalActivitiesRecruitRewardCmd.new()
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("returnUid", CCString:create(uid))
    ret:initWithName("festivalview.data1")
    return ret
end

function FestivalActivitiesRecruitRewardCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("FestivalActivitiesRecruitRewardCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("refresh_recruit_reward", params)
    return true
end

local FestivalActivitiesRecruitGetRewardCmd = class("FestivalActivitiesRecruitGetRewardCmd", LuaCommandBase)
function FestivalActivitiesRecruitGetRewardCmd.create(activityId, returnUid, taskId)
    MyPrint("FestivalActivitiesRecruitGetRewardCmd.create",returnUid, taskId)
    local ret = FestivalActivitiesRecruitGetRewardCmd.new()
    ret:putParam("returnUid", CCString:create(returnUid))
    ret:putParam("taskId", CCString:create(taskId))
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("rewardType", CCInteger:create(1))
    ret:initWithName("festivalview.reward")
    return ret
end

function FestivalActivitiesRecruitGetRewardCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("FestivalActivitiesRecruitGetRewardCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("got_mission_bonus", params)
    return true
end


function FestivalActivitiesRecruitmentRewardView:create (info, activityId)
    local view = FestivalActivitiesRecruitmentRewardView.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentRewardView_ui"):create(view, 0, viewSize)
    if view:initView(info, activityId) then
        return view
    end
    return false
end

function FestivalActivitiesRecruitmentRewardView:ctor ()
	
end

function FestivalActivitiesRecruitmentRewardView:initView (info, activityId)
    self.m_info = info
    self.m_activityId = activityId
    dump(self.m_info, "FestivalActivitiesRecruitmentRewardView:initView~~~~")
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer,-1)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)
    self:setPlayerInfo()
    self:getData()
    return true
end

function FestivalActivitiesRecruitmentRewardView:setPlayerInfo(  )
    local pic = self.m_info.friendPic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local picfraId = ""
    if self.m_info.friendPicfraId and self.m_info.friendPicfraId ~= "" then 
        picfraId = self.m_info.friendPicfraId
    end

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",self.m_info.friendUid, pic, picfraId, self.m_info.friendPicVer, 80)
    self.ui.m_iconSpNode:addChild(head)

    self.ui.m_nameLabel:setString(self.m_info.friendName)

    if tonumber(self.m_info.friendIsOnline) == 0 then
        local dt = getWorldTime() - tonumber(self.m_info.friendOffLineTime)/1000
        local timeStr = ""
        local timedt = 0
        if dt >= 24 * 60 * 60 then
            timedt = dt / (24 * 60 * 60)
            timeStr = tostring(math.floor(timedt)) .. getLang("105592")
        elseif dt >= 60 * 60 then
            timedt = dt / (60 * 60)
            timeStr = tostring(math.floor(timedt)) .. getLang("105591")
        elseif dt >= 60 then
            timedt = dt/60
            timeStr = tostring(math.floor(timedt)) .. getLang("105590")
        else
            timeStr = "1" .. getLang("105590")
        end
        timeStr = timeStr .. " " .. getLang("105593")
        self.ui.m_timeLabel:setString(timeStr)
        self.ui.m_timeLabel:setColor(cc.c3b(222, 222, 222))
    else
        self.ui.m_timeLabel:setString(getLang("115242"))
        self.ui.m_timeLabel:setColor(cc.c3b(110, 222, 0))
    end

    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    else
        dump("error:dragon gift bg icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "banner.png")
        -- self.ui.m_pNodePic:setScale(1)
    end
    local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
    self.ui.m_moneyLabel1:setString(getLang("4249621"))
    if tinfo then      
        self.ui.m_moneyLabel2:setString("$"..tinfo:call("getCNT"))
    else
        self.ui.m_moneyLabel2:setString("$0")
    end
end

function FestivalActivitiesRecruitmentRewardView:getData(  )

    local cmd = FestivalActivitiesRecruitRewardCmd.create(self.m_activityId, self.m_info.friendUid)
    cmd:send()
end

function FestivalActivitiesRecruitmentRewardView:setData( dict )
    if not dict then 
        return
    end
    local tbl = dictToLuaTable(dict)
    dump(tbl, "FestivalActivitiesRecruitmentRewardView:setData~~~~~")
    self.m_taskList = tbl.taskInfos
    self:setMissionList()
end

function FestivalActivitiesRecruitmentRewardView:setMissionList()
    self.m_showData = {}
    local tempTbl1 = {}
    local tempTbl2 = {}
    local tempTbl3 = {}
    for k, v in pairs(self.m_taskList or {}) do
        v.playerInfo = self.m_info
        
        if v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) <= tonumber(v.taskProcessNum) then 
            table.insert(tempTbl1, v) --已完成未领取
        elseif v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) > tonumber(v.taskProcessNum) then 
            table.insert(tempTbl2, v) --已完成未领取
        else
            table.insert(tempTbl3, v) --已完成未领取
        end
    end
    function sortByTaskIndex(a,b)
        return tonumber(a.taskIndex) < tonumber(b.taskIndex)
    end
    table.sort(tempTbl1, sortByTaskIndex)
    table.sort(tempTbl2, sortByTaskIndex)
    table.sort(tempTbl3, sortByTaskIndex)
    for k,v in pairs(tempTbl1) do 
        self.m_showData[#self.m_showData+1] = v
    end
    for k,v in pairs(tempTbl2) do 
        self.m_showData[#self.m_showData+1] = v
    end
    for k,v in pairs(tempTbl3) do 
        self.m_showData[#self.m_showData+1] = v
    end

    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
end

function FestivalActivitiesRecruitmentRewardView:onClickGetRewardBtn( dict )
    local tbl = dictToLuaTable(dict)
    local taskId = tbl.taskId
    local cmd = FestivalActivitiesRecruitGetRewardCmd.create(self.m_activityId, self.m_info.friendUid, taskId)
    cmd:send()
end

function FestivalActivitiesRecruitmentRewardView:onFinished( dict)
    local tbl = dictToLuaTable(dict)
    if tbl.rewardArray then 
        GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
        local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId)
        if tinfo then
            local cnt = tinfo:call("getCNT")
            self:showParticle()
            self.ui.m_moneyLabel2:setString("$"..tostring(cnt))
        end
    end
end

function FestivalActivitiesRecruitmentRewardView:showParticle( )
    local sc = cc.ScaleTo:create(0.5,1.4)
    local sc2 = cc.ScaleTo:create(0.1,1)
    local sequence = cc.Sequence:create(sc,sc2)
    self.ui.m_moneyLabel2:runAction(sequence)
end

function FestivalActivitiesRecruitmentRewardView:onEnter ()
    self:setTitleName(getLang("4250093"))
    registerScriptObserver(self, self.setData, "refresh_recruit_reward")
    registerScriptObserver(self, self.onClickContectBtn, "contect_friend")
    registerScriptObserver(self, self.onClickGetRewardBtn, "get_recruitment_reward")
    registerScriptObserver(self, self.onFinished, "got_mission_bonus") 


end

function FestivalActivitiesRecruitmentRewardView:onExit ()
    unregisterScriptObserver(self, "refresh_recruit_reward")
    unregisterScriptObserver(self, "contect_friend")
    unregisterScriptObserver(self, "get_recruitment_reward")
    unregisterScriptObserver(self, "got_mission_bonus")
end

function FestivalActivitiesRecruitmentRewardView:onTouchBegan( x,y )
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")

    return true
end
function FestivalActivitiesRecruitmentRewardView:onTouchMoved( x,y )
    
end

function FestivalActivitiesRecruitmentRewardView:onTouchEnded( x,y )

end

function FestivalActivitiesRecruitmentRewardView:onClickUseBtn(  )
    local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
    PopupViewController:addPopupInView(view)
end

function FestivalActivitiesRecruitmentRewardView:onClickContectBtn(  )
    MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.friendName, self.m_info.friendUid)
end


return FestivalActivitiesRecruitmentRewardView

