----------------------------
-- Author: Elex
-- Date: 2019-05-14 Tuesday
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
local NationalWarMapSearchView_ui = class("NationalWarMapSearchView_ui")

--#ui propertys


--#function
function NationalWarMapSearchView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarMapSearchView_ui.new()
	CustomUtility:LoadUi("NationalWarMapSearchView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarMapSearchView_ui:initLang()
end

function NationalWarMapSearchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarMapSearchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarMapSearchView_ui:onSearchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchButtonClick", pSender, event)
end

function NationalWarMapSearchView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NationalWarMapSearchView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NationalWar.NationalWarMapSearchCell", 1, 20, "NationalWarMapSearchCell")
end

function NationalWarMapSearchView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarMapSearchView_ui

