----------------------------
-- Author: Elex
-- Date: 2024-06-07 Friday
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
local SkyCityScienceInfoView_ui = class("SkyCityScienceInfoView_ui")

--#ui propertys


--#function
function SkyCityScienceInfoView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityScienceInfoView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityScienceInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityScienceInfoView_ui:initLang()
end

function SkyCityScienceInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityScienceInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityScienceInfoView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SkyCityScienceInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.SkyCity.Science.SkyCityScienceAllInfoCell", 1, 20, "SkyCityScienceAllInfoCell")
end

function SkyCityScienceInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityScienceInfoView_ui

