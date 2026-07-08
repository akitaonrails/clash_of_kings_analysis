
local KingReturnView = class("KingReturnView",
    function()
        return PopupBaseView:create()
    end
)
KingReturnView.__index = KingReturnView


function KingReturnView:create ()
    local view = KingReturnView.new()
    Drequire("game.activity.toNewServer.KingReturnView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
  	return ret
end

function KingReturnView:ctor ()
    self.ctl = ToNewServerController.getInstance()
    self.nodes = {}
    -- self.ctl:requestData()
end

function KingReturnView:initView ()
    if self:init(true, 0) == false then
		dump("KingReturnView init error")
    	return false
    end
    
    -- 八国国战开启后判断是否在神秘海域
    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_NATIONALWAR 
        or  GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_SEA_WAR then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("140329"))
		return false
	end

    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    CCLoadSprite:call("loadDynamicResourceByName", "king_return_face")
		
    self:registerTouchFuncs()
    self:setHDPanelFlag(true)

    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    self.mainTitle = "176188"
    self:initHeadTableView()

    return true
end

function KingReturnView:onEnter ()
    self:setTitleName(getLang(self.mainTitle)) -- 王者归来
    registerScriptObserver(self, self.refreshHeadTableView, 'ToNewServerController:refreshFromData')  -- 获取数据更新

    local function fun(ref)
        local key = ref:getCString()
        self:jumpToIndexView(key)
    end
    local handler1 = self:registerHandler(fun)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'KingReturnView:jumpToIndexView') --跳到指定页签

    local function callback2()
        local ctl = ToNewServerController.getInstance()
        if ctl.status == 5 or ctl.status == 1 then
            CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("mission"))
        else
            PopupViewController:call("goBackPopupView")
        end
    end
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, 'KingReturnView:getMoreMoney')

    registerScriptObserver(self, self.getLoginDataBack, 'refersh_ToNewServer_login_bonus_data')
    registerScriptObserver(self, self.getFriendMissionDataBack, 'refersh_friend_mission_bonus_data')
    registerScriptObserver(self, self.closeView, "close_KingReturnView")
end



function KingReturnView:onExit ()
    unregisterScriptObserver(self, 'ToNewServerController:refreshFromData')  -- 获取数据更新
    CCSafeNotificationCenter:unregisterScriptObserver(self,'KingReturnView:jumpToIndexView')
    CCSafeNotificationCenter:unregisterScriptObserver(self,'KingReturnView:getMoreMoney')
    unregisterScriptObserver(self, 'refersh_ToNewServer_login_bonus_data')
    unregisterScriptObserver(self, 'refersh_friend_mission_bonus_data')
    unregisterScriptObserver(self, 'close_KingReturnView')
end

function KingReturnView:closeView(  )
    self:call("closeSelf")
end

function KingReturnView:getLoginDataBack( params )
    local tbl = dictToLuaTable(params)
    local nums = 0
    for k,v in pairs(tbl.dailyLoginArray or {}) do
        if tonumber(v.state) == 1 then
            nums = nums + 1
        end
    end
    ToNewServerController.getInstance().loginCtl.tipsNum = nums
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
end

function KingReturnView:getFriendMissionDataBack( params )
    local tbl = dictToLuaTable(params)
    local taskList = tbl.taskInfos
    local tipsNum = 0
    for k, v in pairs(taskList or {}) do
        if v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) <= tonumber(v.taskProcessNum) then 
            tipsNum = tipsNum + 1
        end
    end
    ToNewServerController.getInstance().friendMissionCtl.tipsNum = tipsNum
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
end

function KingReturnView:onTouchBegan (x, y)
    return true
end

function KingReturnView:onTouchMoved (x, y)

end

function KingReturnView:onTouchEnded (x, y)

end

function KingReturnView:initTipsNum(  )
    for key,value in pairs(self.ctrlTbl) do
        if value.key == "mission" then
            -- if CCCommonUtilsForLua:isFunOpenByKey("k_return_fixedquest") then
            --     ToNewServerController.getInstance():getMissionData_v2()
            -- end
        elseif value.key == "discount" then
            ToNewServerController.getInstance().discountCtl:requestRewardState()
            local xmlData = {}
            local XMLData = CCCommonUtilsForLua:getGroupByKey("lucky_return_exchange")
            for k,v in pairs(XMLData or {}) do
                local rwdId = v.reward
                --加载一下
                -- GlobalData:call("checkAndRequestRewardData", rwdId)
                local _itemId = k
                local _price = v.price
                local _picture = v.picture
                if ToNewServerController.getInstance().status == 5 then
                    if v.is_new == "1" then
                        xmlData[_itemId] = {price = _price, leftTime = 1}
                    end
                elseif ToNewServerController.getInstance().status == 1 then
                    if v.is_new == "0" then
                        xmlData[_itemId] = {price = _price, leftTime = 1}
                    end
                else -- 活跃玩家
                    if v.is_new == "1" then
                        xmlData[_itemId] = {price = _price, leftTime = 1}
                    end
                end  
            end
            local tblData = {}
            local deleteFromTblData = ToNewServerController.getInstance().discountCtl:getRewardData() or {}
            local leftTimesData = ToNewServerController.getInstance().discountCtl:getRewardLeftTimesData() or {}
            for k, v in pairs(xmlData) do
                if leftTimesData[k] ~= nil then
                    v.leftTime = leftTimesData[k]
                else
                    v.leftTime = 1
                end
                if deleteFromTblData[k] ~= 1 and v.leftTime ~= 0 then
                    tblData[#tblData+1] = v
                end    
            end
            local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
            local ownGold = 0
            if tinfo then
                ownGold = tinfo:call("getCNT")
            end
            local nums = 0
            for k, v in pairs(tblData or {}) do
                if tonumber(v.price) <= ownGold then
                    nums = nums + 1
                end
            end
            ToNewServerController.getInstance().discountCtl.tipsNum = nums     
        elseif value.key == "login" then 
            ToNewServerController.getInstance():getDailyData()
        elseif value.key == "friendMission" then 
            ToNewServerController.getInstance():getFriendMissionData()
        end
    end
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")

end

function KingReturnView:initHeadTableView ()
    -- local mainCtrler = Drequire("game.WelfareIntegrate.KingReturnController").new()
    self.curSelectIndex = 1
    self.ctl:refreshActivityTbl()
    self.ctrlTbl = self.ctl:getAvailableActivityTbl()
    --dump(self.ctrlTbl, " self.ctrlTbl is: ")

    self:refreshHeadTableView()
    self:initTipsNum()
end

function KingReturnView:refreshHeadTableView ()
    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)

    -- 只有一项时，隐藏选择栏
    if #self.ctrlTbl <= 1 then
        self.ui.m_headListNode:setVisible(false)
        self.ui.m_headLine:setVisible(false)
        local size = self.ui.m_contentNode:getContentSize()
        local height = self.ui.m_headListNode:getContentSize().height
        self.ui.m_contentNode:setContentSize(cc.size(size.width, size.height + height))
        self.ui.m_contentNode:setPositionY(self.ui.m_contentNode:getPositionY() + height)
        self.contentViewSize = self.ui.m_contentNode:getContentSize()
        self.mainTitle = "4249891"
    end

    local cell = self.ui.m_headTableView:cellAtIndex(0)
    if cell then
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function KingReturnView:jumpToIndexView(key)
    if key == nil then key = "discount" end

    local index = 0
    for i, ctl in ipairs(self.ctrlTbl) do
        if ctl.key == key then
            index = i - 1
            break
        end
    end

    local min = self.ui.m_headTableView:minContainerOffset()
    local max = self.ui.m_headTableView:maxContainerOffset()
    local off = self.ui.m_headTableView:getContentOffset()
    local offX = max.x - (index + 1) * 142
    if offX < min.x then offX = min.x end
    self.ui.m_headTableView:setContentOffset(ccp(offX, off.y))


    local cell = self.ui.m_headTableView:cellAtIndex(index)
    if cell then
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function KingReturnView:tableCellTouched (tab, cell)
    local curInfo = cell:getDataInfo()
    -- dump(curInfo, 'KingReturnView:tableCellTouched')
    if curInfo and curInfo.beSelect then
        return
    end

    if self.curSelectIndex and self.ctrlTbl[self.curSelectIndex] then
        local oldCell = tab:cellAtIndex(self.curSelectIndex - 1)
        self.ctrlTbl[self.curSelectIndex].beSelect = false
        if oldCell then
            oldCell:setSelectState(false)
        end
    end
    self.curSelectIndex = curInfo.index

    for _, node in pairs(self.nodes) do node:setVisible(false) end

    if self.nodes[tostring(self.curSelectIndex)] then
        self.nodes[tostring(self.curSelectIndex)]:setVisible(true)
        if self.nodes[tostring(self.curSelectIndex)].showCallback then
            self.nodes[tostring(self.curSelectIndex)]:showCallback()
        end
    else
        local node = curInfo.ctrl:createView(self.contentViewSize)
        if node then
            self.ui.m_contentNode:addChild(node)
            self.nodes[tostring(self.curSelectIndex)] = node
        end
    end
    cell:setSelectState(true)
end


return KingReturnView

