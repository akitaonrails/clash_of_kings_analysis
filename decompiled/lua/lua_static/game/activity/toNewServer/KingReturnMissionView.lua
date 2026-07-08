
local KingReturnMissionView = class("KingReturnMissionView", function()
    return cc.Layer:create()
end)

function KingReturnMissionView:create(viewSize)
    local view = KingReturnMissionView.new()
    Drequire("game.activity.toNewServer.KingReturnMissionView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnMissionView:ctor()
	MyPrint('KingReturnMissionView:ctor')
	self.ctl = ToNewServerController.getInstance().missionCtl
	ToNewServerController.getInstance():getMissionData()
end

function KingReturnMissionView:initView()
    --dump("KingReturnMissionView:initView+++")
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
    self.ui.m_numLabel:setString(getLang("4249621"))
    if tinfo then      
        self.ui.m_dollorLabel:setString("$"..tinfo:call("getCNT"))
    else
        self.ui.m_dollorLabel:setString("$0")
    end
    -- self:initData()
    local label_wid = self.ui.m_dollorLabel:getContentSize().width
    self.ui.m_getMoreNode:setPositionX(self.ui.m_dollorLabel:getPositionX()+label_wid + 60)

    return true
end

function KingReturnMissionView:cellSizeForTable(table, index)
    if self.m_showData[index+1].type ~= nil then
        if self.m_showData[index+1].type == "dayTime" or self.m_showData[index+1].type == "weekTime" then 
            return 640, 50
        end
    end
    return 640,135
end


function KingReturnMissionView:updateTime( dt )
    local now = getTimeStamp()

end

function KingReturnMissionView:onFinished( params )
    local tbl = dictToLuaTable(params)
    local tinfo =  ToolController:call("getToolInfoForLua", tonumber(tbl.dollarData.itemId))
    if tinfo then
        tinfo:call("setCNT",tonumber(tbl.dollarData.count))
    end
    self:showParticle()
    self.ui.m_dollorLabel:setString("$"..tbl.dollarData.count)
end

function KingReturnMissionView:showParticle( )
    local sc = cc.ScaleTo:create(0.5,1.4)
    local sc2 = cc.ScaleTo:create(0.1,1)
    local sequence = cc.Sequence:create(sc,sc2)
    self.ui.m_dollorLabel:runAction(sequence)
end


function KingReturnMissionView:onEnter()
    registerScriptObserver(self, self.getDataBack, 'refersh_mission_bonus_data')
    registerScriptObserver(self, self.onFinished, "got_mission_bonus") 
    
end

function KingReturnMissionView:onExit()
    unregisterScriptObserver(self, 'refersh_mission_bonus_data')
    unregisterScriptObserver(self, "got_mission_bonus")
    
end

function KingReturnMissionView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnLevel"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnMissionView:getDataBack(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "KingReturnMissionView:getDataBack!!!!")
    self:initData(params)
end

function KingReturnMissionView:initData(params)
    local tbl = dictToLuaTable(params)
    self.m_showData = {}
    self.m_showData[#self.m_showData+1] = {type = "dayTime", endTime = GlobalDataCtr.getTomorrowTime()}      
    for i=1 , #tbl.taskArray do
        if tbl.taskArray[i].weekly == "0" then 
            self.m_showData[#self.m_showData+1] = tbl.taskArray[i]
        end
    end
    self.m_showData[#self.m_showData+1] = {type = "weekTime", endTime = (tonumber(tbl.lastRefreshWeeklyTasksTime) + (7*24*60*60*1000))/1000}
    for i=1 , #tbl.taskArray do
        if tbl.taskArray[i].weekly == "1" then 
            self.m_showData[#self.m_showData+1] = tbl.taskArray[i]
        end
    end
    
    -- dump(self.m_showData, "KingReturnMissionView:initData~~~")
    local nums = 0
    for k, v in pairs(self.m_showData or {}) do
        if v.state == "1" then
            nums = nums + 1
        end
    end
    self.ctl.tipsNum = nums
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    self:initRewardList()
end

function KingReturnMissionView:initRewardList()
    -- dump(self.m_showData, "show data++",10)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    self:pushUpdateTipCountMsg()
end

function KingReturnMissionView:onClickUseBtn(  )
    CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("discount"))
end
return KingReturnMissionView

