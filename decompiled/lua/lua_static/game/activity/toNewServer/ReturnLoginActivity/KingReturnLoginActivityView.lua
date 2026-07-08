
local KingReturnLoginActivityView = class("KingReturnLoginActivityView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function KingReturnLoginActivityView:create (viewSize, ctrl)
    local view = KingReturnLoginActivityView.new(ctrl)
    view:setContentSize(viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnLoginActivityView:ctor (ctrl)
    MyPrint('KingReturnLoginActivityView:ctor')
    self.ctrl = ctrl
end

function KingReturnLoginActivityView:initView(viewSize)
    local baseNode = cc.Node:create()
    self:addChild(baseNode)
    self.m_listNode = cc.Node:create()
    registerNodeEventHandler(self)

    -- 这里因为原始cell大小为514，所以此处tableview的大小缩一下
    local scale = 640/514
    baseNode:setScale(scale)
    baseNode:addChild(self.m_listNode)
    viewSize.height = viewSize.height - 6
    local newSize = cc.size(viewSize.width / scale, viewSize.height / scale)
    self.m_listNode:setContentSize(newSize)
    addTestLayerColor(self.m_listNode)
    TableViewSmoker:createView(self, "m_listNode", "game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityCell", 1, 3, "ActivityPageCell")
    self:getActivityData()
    -- self:setActivityView()
    return true
end

function KingReturnLoginActivityView:onEnter ()
    dump("KingReturnLoginActivityView:onEnter !!!!!!!!!!!!")
    -- registerScriptObserver(self, self.refreshMonthView, PAYMENT_COMMAND_RETURN)
    -- registerScriptObserver(self, self.refreshMonthView, GOLDEXCHANGE_SHOW_COMMAND)
    -- registerScriptObserver(self, self.refreshExchangeView, "GoldExchange.Change.end")
end

function KingReturnLoginActivityView:onExit ()
    dump("KingReturnLoginActivityView:onExit !!!!!!!!!!!!")
    -- unregisterScriptObserver(self, 'GoldExchange.Change.end')
end

function KingReturnLoginActivityView:getActivityData ()
    dump("KingReturnLoginActivityView:getActivityData !!!!!!!!!!!!")
    local tbl = {}
    local tmpTbl = {
        ["57397"] = {id = "57397"},
        ["57398"] = {id = "57398"},
    }
    
    for i, data in pairs(tmpTbl) do
        local getActObj = ActivityController:call("getActObj", data.id)
        if getActObj then
            local endTime = tonumber(getActObj:getProperty("endTime"))
            if endTime > 0 and getWorldTime() <= endTime then
                tbl[#tbl + 1] = {
                    id = data.id,
                    actObj = getActObj,
                    parent = self.m_listNode,
                }
            end
        end
    end

    self.m_activityList = tbl
    dump(self.m_activityList, "self.m_activityList is: ")
    TableViewSmoker:refreshTableView(self, "m_listNode", self.m_activityList)
end

return KingReturnLoginActivityView

