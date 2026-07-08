----------------------------
-- Author: Elex
-- Date: 2018-01-16 Tuesday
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
local AASample_ui = class("AASample_ui")

--#ui propertys


--#function
function AASample_ui:create(owner, viewType)
	local ret = AASample_ui.new()
	CustomUtility:LoadUi("AASample.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AASample_ui:initLang()
end

function AASample_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AASample_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AASample_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView29", "", 2, 0, "ABUpgradecell")
end

function AASample_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AASample_ui

