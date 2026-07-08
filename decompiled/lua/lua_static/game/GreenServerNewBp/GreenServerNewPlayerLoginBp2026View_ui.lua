----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local GreenServerNewPlayerLoginBp2026View_ui = class("GreenServerNewPlayerLoginBp2026View_ui")

--#ui propertys


--#function
function GreenServerNewPlayerLoginBp2026View_ui:create(owner, viewType, paramTable)
	local ret = GreenServerNewPlayerLoginBp2026View_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GreenServerNewPlayerLoginBp2026View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerNewPlayerLoginBp2026View_ui:initLang()
end

function GreenServerNewPlayerLoginBp2026View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerNewPlayerLoginBp2026View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerNewPlayerLoginBp2026View_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GreenServerNewPlayerLoginBp2026View_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

function GreenServerNewPlayerLoginBp2026View_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Cell", 1, 10, "GreenServerNewPlayerLoginBp2026Cell")
end

function GreenServerNewPlayerLoginBp2026View_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerNewPlayerLoginBp2026View_ui

