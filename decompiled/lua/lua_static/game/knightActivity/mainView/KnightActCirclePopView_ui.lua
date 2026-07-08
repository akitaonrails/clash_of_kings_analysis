----------------------------
-- Author: Elex
-- Date: 2020-06-30 Tuesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local KnightActCirclePopView_ui = class("KnightActCirclePopView_ui")

--#ui propertys


--#function
function KnightActCirclePopView_ui:create(owner, viewType, paramTable)
	local ret = KnightActCirclePopView_ui.new()
	CustomUtility:LoadUi("KnightActCirclePopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightActCirclePopView_ui:initLang()
end

function KnightActCirclePopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightActCirclePopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightActCirclePopView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function KnightActCirclePopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.knightActivity.mainView.KnightActPreCell", 1, 4, "KnightActPreCell")
end

function KnightActCirclePopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightActCirclePopView_ui

