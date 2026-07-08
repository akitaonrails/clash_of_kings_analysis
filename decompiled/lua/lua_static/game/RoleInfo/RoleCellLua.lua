-- 领主详情 战斗资料cell
local RoleCellLua = class("RoleCellLua",
    function()
        return cc.Layer:create()
    end
)

local CellType = {
    TITLE = 1,
    INFO = 2,
    HISTORY = 3,
}

function RoleCellLua:create(param, idx)
    local view = RoleCellLua.new()
    Drequire("game.RoleInfo.RoleCellLua_ui"):create(view, 1)
    if view:initNode(param, idx) then
        return view
    end
end

function RoleCellLua:initNode(param, idx)
    self:refreshCell(param, idx)
    return true
end

function RoleCellLua:refreshCell(param, idx)
    self.param = param
    self.cellType = param.cellType
    self.btnType = param.btnType
    self.battleType = param.battleType
    self.uid = param.uid or ""

    self.ui.m_node1:setVisible(self.cellType == CellType.TITLE)
    self.ui.m_node2:setVisible(self.cellType == CellType.INFO)
    self.ui.m_node3:setVisible(self.cellType == CellType.HISTORY)
    if self.cellType == CellType.TITLE then
        local title = param.title
        if not CCCommonUtilsForLua:isFunOpenByKey("load_detail_new_power") and self.btnType == 1 then
            title = getLang("53110095")
        end
        self.ui.m_lblTitle:setString(title)
        self.ui.m_btnInfo:setVisible(self.btnType == 1 or self.btnType == 2 or self.btnType == 3)
    elseif self.cellType == CellType.INFO then
        self.ui.m_nameTxt:setString(param.name)
        self.ui.m_valueTxt:setString(param.value)
        self.ui.m_bg1:setVisible(param.bgType ~= 0)
        local defLan = LocalController:call("getLanguageFileName")
        if defLan == "en" then
            setMaxScaleXByWidth(self.ui.m_nameTxt, 630)
        else
            setMaxScaleXByWidth(self.ui.m_nameTxt, 460)
        end
    elseif self.cellType == CellType.HISTORY then
        self.ui.m_bg1:setVisible(param.bgType ~= 0)
    end

    self.ui.m_nameTxt:setColor(ccc3(184, 172, 132))
    self.ui.m_valueTxt:setColor(ccc3(184, 172, 132))
    self.ui.m_nameTxt:setPositionX(-290)
    if CCCommonUtilsForLua:isFunOpenByKey("load_detail_new_power") then
        if param.show_type ~= nil then
            if param.show_type == "1" then
                self.ui.m_nameTxt:setColor(ccc3(246, 232, 154))
                self.ui.m_valueTxt:setColor(ccc3(246, 232, 154))
            else
                self.ui.m_nameTxt:setColor(ccc3(184, 172, 132))
                self.ui.m_valueTxt:setColor(ccc3(184, 172, 132))
                self.ui.m_nameTxt:setPositionX(-270)
            end
        end
    end
end

function RoleCellLua:onEnter()
   
end

function RoleCellLua:onExit()
    
end

function RoleCellLua:onClickBtnInfo(pSender, event)
    if self.btnType == 1 then
        local key = "53110094"
        if CCCommonUtilsForLua:isFunOpenByKey("load_detail_new_power") then
            key = "683844"
        end
        local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(key))
        PopupViewController:addPopupView(view)
    elseif self.btnType == 2 then
        local view = Drequire("game.role.RoleCrossbattleStatusView").create(self.uid)
        PopupViewController:call("addPopupView", view)
    elseif self.btnType == 3 then
        local view = Drequire("game.role.RoleMilitaryCapabilityView").create(self.uid)
        PopupViewController:call("addPopupView", view)
    end
end

function RoleCellLua:onClickHistory(pSender, event)
    local  rp= {
		{"battleType",CCInteger:create(atoi(self.battleType))},
	}
	utils.requestServer('bdh.getHistoryData', rp, nil, function ( tbl )
        dump( tbl, 'bdh.getHistoryData,,,' , 10)
    
    end )
end

return RoleCellLua