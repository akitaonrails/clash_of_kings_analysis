-- 联盟锦标赛阵型
local ConferenceTournamentSoldierView = class("ConferenceTournamentSoldierView",
function()
    return PopupBaseView:create()
end)

function ConferenceTournamentSoldierView:create(data)
    local view = ConferenceTournamentSoldierView.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentSoldierView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function ConferenceTournamentSoldierView:initView(data)
    self.data = data
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    self:initTouchLayer() 

    utils.requestServer('allianceTournament.requestPreview', {{"uid", CCString:create(self.data.uid)}}, nil, function ( tbl )
        -- dump( tbl, 'allianceTournament.requestPreview ,,,' , 10)
        self:initList(tbl)
    end )
end

function ConferenceTournamentSoldierView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function ConferenceTournamentSoldierView:initList(tbl)
    self.ui.m_titleLabel:setString(getLang("52248373", self.data.name))

    local totalSoldierNum = 0
    self.m_data = {}
    if not string.isNilOrEmpty(tbl.generalId) and tbl.generalLevel then
        local tempInfo = {
            itemId = tbl.generalId,
            itemNum = tonumber(tbl.generalLevel),
            itemType = 1,
        }
        table.insert(self.m_data, #self.m_data + 1, tempInfo)
    end
    if not string.isNilOrEmpty(tbl.dragonItemId) and tbl.dragonLevel and tbl.dragonItemId ~= "0" then
        local tempInfo = {
            itemId = tbl.dragonItemId,
            itemNum = tonumber(tbl.dragonLevel),
            itemType = 2,
        }
        table.insert(self.m_data, #self.m_data + 1, tempInfo)
    end
    if tbl.soliders then
        for key,value in pairs (tbl.soliders) do
            totalSoldierNum = totalSoldierNum + tonumber(value)
            local tempInfo = {
                itemId = key,
                itemNum = tonumber(value),
                itemType = 3,
            }
            table.insert(self.m_data, #self.m_data + 1, tempInfo)
        end
    end

    self.ui.m_allLabel:setString(getLang("52248374") .. "  " .. totalSoldierNum)     -- 52248374=出战部队

    local dataNew = {}
    local oneArrData = {}
    for i=1, #self.m_data do
        if i%2 == 0 then
            table.insert( oneArrData, #oneArrData + 1, self.m_data[i] )
            table.insert( dataNew, #dataNew + 1, oneArrData )
            oneArrData = {}
        else
            table.insert( oneArrData, #oneArrData + 1, self.m_data[i] )
            if i == #self.m_data then
                table.insert( dataNew, #dataNew + 1, oneArrData )
                oneArrData = {}
            end
        end
    end

    self.ui:setTableViewDataSource("m_listTableView", dataNew)
end

function ConferenceTournamentSoldierView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function ConferenceTournamentSoldierView:onTouchMoved(x, y)

end

function ConferenceTournamentSoldierView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

return ConferenceTournamentSoldierView