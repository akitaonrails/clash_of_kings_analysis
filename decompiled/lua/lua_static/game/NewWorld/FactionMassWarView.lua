
local FactionMassWarView = class('FactionMassWarView', function ( ... )
	return PopupBaseView:create()
end)

function FactionMassWarView.create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    CCLoadSprite:call("loadDynamicResourceByName", "avatar_icon2")
    local view = FactionMassWarView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionMassWarView.ccbi", 0,nil,true,{
        "onClickTips", "onClickTab1", "onClickTab2", "onClickTab3", "onClickTab4","onClickResult"
		}
	)
    if view:initView(param) then
        return view
    end
end

function FactionMassWarView:initView( param )
	self.m_massCtrl = require("game.NewWorld.FactionController").getInstance()
    gNotifierCenter:listen(self.m_massCtrl.m_refreshMassDataKey, self.onGetDataBack, self)
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomNode, NODEPOS_X.BOTTOM)
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_listView, NODEPOS_X.CENTER)
    local tabBtnList = {}
    for i = 1, 4 do
        tabBtnList[i] = self.ui["m_tabBtn"..i]
        local name = self.m_massCtrl:getNameByIndex(i)
        CCCommonUtilsForLua:setButtonTitle(tabBtnList[i], name)
    end
    self.m_tabBtnList = tabBtnList
    self.m_data = {}
    if param.index then
        self:onClickTabByIndex(param.index or 1)
    elseif param.marchId then
        self.m_marchId = param.marchId
        self:onClickTabByIndex(1)
    elseif param.checkFaction then
        self.m_checkFaction = param.checkFaction
    end
    self:initTableView()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnResult, getLang("115203"))
    self.m_massCtrl:reqSeverFactionMassInfo()
    return true
end

function FactionMassWarView:initTableView()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listView", "game.NewWorld.FactionMassWarCell", 1, 5, "FactionMassWarCell")
end

function FactionMassWarView:setTableViewDataSource(tvName, data)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionMassWarView:tableCellTouched(table, cell)
    local massInfo = cell.m_info.massInfo
    if massInfo.m_faction == tostring(self.m_massCtrl.factionNum) then
        local teamId = massInfo.m_teamId
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceWarDetailView"), "name")
        dict:setObject(CCString:create("4"), "specialMass")
        dict:setObject(CCString:create(tostring(teamId)), "teamUuid")
        LuaController:call("openPopViewInLua", dict) 
    end
end


function FactionMassWarView:onEnter( ... )
    self:setTitleName(getLang("671957"))
end

function FactionMassWarView:onExit( ... )
end

function FactionMassWarView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionMassWarView:onGetDataBack()
    self.m_data = {}
    for i = 1, 4 do
        self.m_data[i] = {}
    end
	local data = self.m_massCtrl:getFactionMassInfoData()
    for i, info in pairs(data) do
        if not self.m_checkFaction or info.m_faction == tostring(self.m_massCtrl.factionNum) then
            local pointId = info.m_targetId or info.targetId
            local index = self.m_massCtrl:getIndexByPoint(pointId)
            local tbl = self.m_data[index]
            tbl[#tbl + 1] = info
            self.m_data[index] = tbl
            if not string.isNilOrEmpty(self.m_marchId) and not table.isNilOrEmpty(info.m_member) then
                local marchInfo = table.find(info.m_member,function(cur)
                    return cur.m_uuid == self.m_marchId
                end)
                if marchInfo then
                    self:onClickTabByIndex(index)
                end
            end
        end
    end
    
    if self.m_checkFaction and not self.m_hadInitTab then
        self.m_hadInitTab = true
        local find_idx = 1
        for index = 1, 4 do
            if not table.isNilOrEmpty(self.m_data[index]) then
                find_idx = index
                break
            end
        end
        self:onClickTabByIndex(find_idx)
    end

    self:refreshTableViewData()
end

function FactionMassWarView:refreshTableViewData()
    local zuduiTbl = {}
    local gerenTbl = {}
    local index = self.m_curIndex
    for i, data in pairs(self.m_data[index] or {}) do
        local tmp = {
            massInfo = data,
            index = i,
        }
        if data.m_battleType == 2 or data.m_battleType == 3 then
            zuduiTbl[#zuduiTbl + 1] = tmp
        else
            gerenTbl[#gerenTbl + 1] = tmp
        end
    end
    for i, info in pairs(gerenTbl) do
        zuduiTbl[#zuduiTbl + 1] = info
    end
    self:setTableViewDataSource("m_listView", zuduiTbl)
end

function FactionMassWarView:onClickTabByIndex(index)
    if self.m_curIndex == index then
        return
    end
    self.m_curIndex = index
    for i = 1, 4 do
        local ret = i ~= index
        self.m_tabBtnList[i]:setEnabled(ret)
    end
    self:refreshTableViewData()
end

function FactionMassWarView:onClickTab1()
    self:onClickTabByIndex(1)
end

function FactionMassWarView:onClickTab2()
    self:onClickTabByIndex(2)
end

function FactionMassWarView:onClickTab3()
    self:onClickTabByIndex(3)
end

function FactionMassWarView:onClickTab4()
    self:onClickTabByIndex(4)
end

function FactionMassWarView:onClickResult()
    local view = Drequire("game.NewWorld.FactionWarResultView").create(self.m_massCtrl.factionNum)
    PopupViewController:addPopupInView(view)
end


return FactionMassWarView