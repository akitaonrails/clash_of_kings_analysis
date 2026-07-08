local RoleCrossbattleStatusView = class("RoleCrossbattleStatusView",
    function()
        return PopupBaseView:create()
    end
)
RoleCrossbattleStatusView.__index = RoleCrossbattleStatusView

------------------------ 协议bufen Start ------------------------
local roleCrollBattleInfo = class("roleCrollBattleInfo", LuaCommandBase)
function roleCrollBattleInfo.create(callBack, uid)
    local ret = roleCrollBattleInfo.new()
    ret:initWithName("playercrossinfo.get")
    ret._callBack = callBack
    dump(uid, " roleCrollBattleInfo.create() ~~~~~~~~~~uid is: ")
    if uid and uid ~= "" then
        ret:putParam("uid", CCString:create(uid))
    end
    dump(" roleCrollBattleInfo.create() ~~~~~~~~~~")
    return ret
end

function roleCrollBattleInfo:handleReceive(dict)
    dump(" roleCrollBattleInfo.handleReceive() ~~~~~~~~~~")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end
------------------------ 协议bufen Ended ------------------------



function RoleCrossbattleStatusView.create(uid)
    local view = RoleCrossbattleStatusView.new()
    Drequire("game.role.RoleCrossbattleStatusView_ui"):create(view, 0)
    if view:initView(uid) then
        return view
    end
end

function RoleCrossbattleStatusView:initView(uid)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_uid = uid
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    self.ui.m_titleText:setString(getLang("138581"))

    self.ui.m_descriptionText:setString(getLang("138582"))

    local function callBack(data)
        self:getDataBack(data)
    end
    local cmd = roleCrollBattleInfo.create(callBack, self.m_uid)
    cmd:send()
    -- callBack({})
    return true
end


function RoleCrossbattleStatusView:onEnter()
    -- 获取数据

end

function RoleCrossbattleStatusView:onExit()

end

-- function RoleCrossbattleStatusView:update(dt)
-- end

function RoleCrossbattleStatusView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchLayer, x, y) then
        self.touchType = 1
    end
    return true
end

function RoleCrossbattleStatusView:onTouchMoved(x, y)

end

function RoleCrossbattleStatusView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchLayer, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function RoleCrossbattleStatusView:getDataBack(param)
    dump(param, "RoleCrossbattleStatusView getDataBack data is: ")
    local data = param
    local recodeData = {
        {key = "crossBattleWin",  dailog = "105011", weight = 1,},
        {key = "crossBattleLose",  dailog = "105012", weight = 2,},
        {key = "crossAttackWin",  dailog = "105013", weight = 3,},
        {key = "crossAttackLose",  dailog = "105014", weight = 4,},
        {key = "crossDefenseWin",  dailog = "105015", weight = 5,},
        {key = "crossWinRate",  dailog = "105016", weight = 6,},
        {key = "crossDetectNum",  dailog = "105017", weight = 7,},
        {key = "crossArmyKill",  dailog = "105018", weight = 8,},
        {key = "crossArmyDead",  dailog = "105019", weight = 9,},
    }
    self.m_dataInfo = {}
    for i, info in pairs(recodeData) do
        -- for test 
        -- data[info.key] = tostring(i* 10000)
        if info.key == "crossWinRate" then
            local win = tonumber(data["crossBattleWin"])
            local lose = tonumber(data["crossBattleLose"])
            local winRate = "0"
            if win and lose then
                if win + lose > 0 then
                    local rate = win / (win + lose) * 100
                    winRate = string.format("%.1f", rate)
                end
            end
            local index = #self.m_dataInfo + 1
            local tbl = {
                index = index,
                dailog = "105016",
                value = tostring(winRate).."%",
                beNumber = false,
            }
            self.m_dataInfo[index] = tbl
        else
            if data[info.key] then
                local index = #self.m_dataInfo + 1
                local tbl = {
                    index = index,
                    dailog = info.dailog,
                    value = tonumber(data[info.key]),
                    beNumber = true,
                }
                self.m_dataInfo[index] = tbl
            end
        end
    end
    
    -- dump(self.m_dataInfo, "RoleCrossbattleStatusView getDataBack self.m_dataInfo is: ")
    self.ui:setTableViewDataSource("m_pTableView23", self.m_dataInfo)
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return RoleCrossbattleStatusView



