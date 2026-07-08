
local KingReturnLevelView = class("KingReturnLevelView", function()
    return cc.Layer:create()
end)

function KingReturnLevelView:create (viewSize)
    local view = KingReturnLevelView.new()
    Drequire("game.activity.toNewServer.KingReturnLevelView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnLevelView:ctor ()
	MyPrint('KingReturnLevelView:ctor')
	self.ctl = ToNewServerController.getInstance().levelCtl
	ToNewServerController.getInstance():sendGetRewardDetail()
end

function KingReturnLevelView:initView ()
    --dump("KingReturnLevelView:initView+++")
    -- CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    -- local spr = nil
    -- local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    -- if icon ~= nil then
    --     spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    -- else
    --     dump("error:dragon gift bg icon is not found+++")
    --     spr = CCLoadSprite:call("createSprite", "banner.png")
    --     self.ui.m_pNodePic:setScale(1)
    -- end
    -- self.ui.m_pNodePic:addChild(spr)
    ToNewServerController.getInstance():getDailyData()
    -- self:initData()
    
   

    return true
end

function KingReturnLevelView:cellSizeForTable (table, index)
    if not self.m_showData[index+1] then
        return 640,150
    end
    local rwd = GlobalData:call("getCachedRewardData", self.m_showData[index+1].reward)
    local rwdData = arrayToLuaTable(rwd)
    local rewardNum = #rwdData + 3
    local width = 640
    local height = 150
    if rewardNum > 1 then
        height = 150 + math.floor((rewardNum-1)/5) * 84
    end
    MyPrint("KingReturnLevelView:cellSizeForTable+++ ", index, rewardNum, width, height)
    return width, height
end

function KingReturnLevelView:onEnter ()
    -- registerScriptObserver(self, self.getDataBack, 'ToNewServerController:refreshFromData')
    registerScriptObserver(self, self.getDataBack, 'refersh_ToNewServer_login_bonus_data')
    
end

function KingReturnLevelView:onExit ()
    -- unregisterScriptObserver(self, 'ToNewServerController:refreshFromData')
    unregisterScriptObserver(self, 'refersh_ToNewServer_login_bonus_data')
    
end



function KingReturnLevelView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnLevel"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnLevelView:getDataBack (params)
    MyPrint('KingReturnLevelView:getDataBack')
    self:initData(params)
end

function KingReturnLevelView:initData (params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "KingReturnLevelView:initData~~")
    self.m_showData = tbl.dailyLoginArray
    self.ui.m_labelDesc:setString(getLang('176190', tbl.goldTotal, tbl.expTotal, tbl.vipScoreTotal))
    local nums = 0
    for k ,v in pairs(self.m_showData or {}) do
        if v.state == "1" then
            nums = nums+1
        end
    end
    self.ctl.tipsNum = nums
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    self:initRewardList()
end

function KingReturnLevelView:initRewardList ()
    -- dump(self.m_showData, "show data++",10)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    self:pushUpdateTipCountMsg()
end

return KingReturnLevelView

