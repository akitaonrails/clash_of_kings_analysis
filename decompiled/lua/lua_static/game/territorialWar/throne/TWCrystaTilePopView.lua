--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            水晶矿 菜单                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

TWCrystaTilePopView = class("TWCrystaTilePopView",function()
    return NewBaseTileLuaInfo:call("create")
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:create( index )
    local ret = TWCrystaTilePopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             如无法获取当前地块数据，则返回false                                                  *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    return true
end

 --[[********************************************************************************************
 * initNodeEvent -- 注册enter 和 exit 生命周期事件                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *            WorldDetailCommand 发送，获取点信息                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    --解析传递过来的数据
    -- http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc
    self.viewData                   = {}
    self.viewData.carriageStartTime = tonumber(data.carriageStartTime) --下一波马车的出发时间 水晶基地
    self.viewData.calcScoreTime     = tonumber(data.calcScoreTime) --下次发晶矿的时间 毫秒 无人占领 设置0

    self:refreshView()
end

 --[[********************************************************************************************
 * refreshView -- 获取点信息后，刷新菜单                                                           *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:refreshView()
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end
    self:call("setButtonCount",    1 )
    setCallBack(getLang("102271"), 1, self.clickInfo, TileButtonState.ButtonInformation)
end

 --[[********************************************************************************************
 * clickInfo -- 详情                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TWCrystaTilePopView:clickInfo()
    TerritorialWarController.getInstance():openCrystaInfoPanel(self.viewData)
    self:closeTile()
end

--[[********************************************************************************************
* closeTile -- 关闭菜单                                                                         *
*                                                                                             *
*=============================================================================================]]
function TWCrystaTilePopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function TWCrystaTilePopView:closeImmediately()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeImmediately")
end