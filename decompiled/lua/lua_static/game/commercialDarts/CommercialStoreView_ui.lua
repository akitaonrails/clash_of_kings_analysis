----------------------------
-- Author: Elex
-- Date: 2019-12-06 Friday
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
local CommercialStoreView_ui = class("CommercialStoreView_ui")

--#ui propertys


--#function
function CommercialStoreView_ui:create(owner, viewType, paramTable)
	local ret = CommercialStoreView_ui.new()
	CustomUtility:LoadUi("CommercialStoreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CommercialStoreView_ui:initLang()
end

function CommercialStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommercialStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CommercialStoreView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CommercialStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FestivalStore.FestivalStoreCell", 1, 5, "FestivalStoreCell")
end

function CommercialStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CommercialStoreView_ui

