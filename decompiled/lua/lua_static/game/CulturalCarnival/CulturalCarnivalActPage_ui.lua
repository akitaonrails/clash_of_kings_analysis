----------------------------
-- Author: Elex
-- Date: 2021-08-24 Tuesday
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
local CulturalCarnivalActPage_ui = class("CulturalCarnivalActPage_ui")

--#ui propertys


--#function
function CulturalCarnivalActPage_ui:create(owner, viewType, paramTable)
	local ret = CulturalCarnivalActPage_ui.new()
	CustomUtility:LoadUi("CulturalCarnivalActPage.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CulturalCarnivalActPage_ui:initLang()
end

function CulturalCarnivalActPage_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CulturalCarnivalActPage_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CulturalCarnivalActPage_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.CulturalCarnival.CulturalCarnivalActCell", 1, 4, "CulturalCarnivalActCell")
end

function CulturalCarnivalActPage_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CulturalCarnivalActPage_ui

