----------------------------
-- Author: Elex
-- Date: 2019-08-08 Thursday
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
local AlchemyStoneSelectView_ui = class("AlchemyStoneSelectView_ui")

--#ui propertys


--#function
function AlchemyStoneSelectView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyStoneSelectView_ui.new()
	CustomUtility:LoadUi("AlchemyStoneSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AlchemyStoneSelectView_ui:initLang()
end

function AlchemyStoneSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyStoneSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyStoneSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.workShop.AlchemyStoneSelectCell", 1, 1, "AlchemyStoneSelectCell")
end

function AlchemyStoneSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AlchemyStoneSelectView_ui

