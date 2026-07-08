local FactionWarResultView = class("FactionWarResultView", PopupBaseView)

function FactionWarResultView:create(factionNum)
    CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2")
    local view = FactionWarResultView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionWarResultView.ccbi", 0,nil,true,{
		"onClickClose"}
	)
    view:initView(factionNum)
    return view
end

function FactionWarResultView:initView(factionNum)
    self.factionNum = tostring(factionNum or 0)
    registerTouchHandler(self)
    self:setTitleName(getLang("115203"))
    self.ui.m_typeTxt:setString(getLang("115232"))
    self.ui.m_attTxt:setString(getLang("115233"))
    self.ui.m_desTxt:setString(getLang("115234"))
    self.ui.m_timeTxt:setString(getLang("115235"))
    self:initTableView()
    self:reqSeverFactionWarResultInfo()
end

function FactionWarResultView:initTableView()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", "game.NewWorld.FactionWarResultCell", 1, 6, "FactionWarResultCell")
end

function FactionWarResultView:setTableViewDataSource(tvName, data)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionWarResultView:onInfoDataBack( tbl )
    local list = {}
    for i, data in pairs(tbl.fightList) do
        data.time = tonumber(data.time)
        data.showTime = GlobalDataCtr.changeTime(math.floor(data.time / 1000))
        list[i] = data
    end

    local function sortFunc(a, b)
        return a.time > b.time
    end
    table.sort(list, sortFunc)

    self.fightList = list
    self:refreshView()
end

function FactionWarResultView:refreshView()
    local tbl = {}
    for i, _info  in pairs(self.fightList) do
        tbl[i] = {
            info = _info,
            myFaction = self.factionNum,
        }
    end
    self:setTableViewDataSource("m_infoList", tbl)
end

function FactionWarResultView:reqSeverFactionWarResultInfo()
    local param = {}
    utils.requestServer( 'clashCivilization.fight.history', 
        pointId, nil, function ( tbl )
            if tolua.isnull(self) == false then
                self:onInfoDataBack(tbl)
            end
    end )
end

function FactionWarResultView:onEnter()
end

function FactionWarResultView:onExit()
end

function FactionWarResultView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
		return true
	end
end

function FactionWarResultView:onTouchEnded(x, y)
    -- if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    -- self:call("closeSelf")
end

function FactionWarResultView:onClickClose()
    self:call("closeSelf")
end

return FactionWarResultView