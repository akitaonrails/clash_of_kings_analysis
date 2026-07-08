----------------------------
-- Author: Elex
-- Date: 2024-08-13 Tuesday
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
local SkyCityScienceView_ui = class("SkyCityScienceView_ui")

--#ui propertys


--#function
function SkyCityScienceView_ui:create(owner, viewType, paramTable)
	local ret = SkyCityScienceView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityScienceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SkyCityScienceView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "672480")
end

function SkyCityScienceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityScienceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityScienceView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function SkyCityScienceView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function SkyCityScienceView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.SkyCity.Science.ScienceCell", 1, 10, "ScienceCell")
end

function SkyCityScienceView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SkyCityScienceView_ui

