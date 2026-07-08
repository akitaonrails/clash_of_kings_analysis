----------------------------
-- Author: Elex
-- Date: 2018-10-29 Monday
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
local SNKMetalSlugMainView_ui = class("SNKMetalSlugMainView_ui")

--#ui propertys


--#function
function SNKMetalSlugMainView_ui:create(owner, viewType, paramTable)
	local ret = SNKMetalSlugMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SNKMetalSlugMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SNKMetalSlugMainView_ui:initLang()
end

function SNKMetalSlugMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SNKMetalSlugMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SNKMetalSlugMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SNKMetalSlugMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.SNKMetalSlug.SNKMetalSlugMainCell", 0, 4, "SNKMetalSlugMainCell")
end

function SNKMetalSlugMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SNKMetalSlugMainView_ui

