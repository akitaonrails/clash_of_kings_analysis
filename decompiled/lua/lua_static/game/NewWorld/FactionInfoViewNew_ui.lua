----------------------------
-- Author: Elex
-- Date: 2023-08-04 Friday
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
local FactionInfoViewNew_ui = class("FactionInfoViewNew_ui")

--#ui propertys


--#function
function FactionInfoViewNew_ui:create(owner, viewType, paramTable)
	local ret = FactionInfoViewNew_ui.new()
	CustomUtility:LoadUi("FactionInfoViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionInfoViewNew_ui:initLang()
	LabelSmoker:setText(self.m_sTitle1, "52660452")
	LabelSmoker:setText(self.m_sTitle2, "52660453")
	LabelSmoker:setText(self.m_sTitle3, "52660454")
	LabelSmoker:setText(self.m_titleTxt, "52660451")
end

function FactionInfoViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionInfoViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionInfoViewNew_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FactionInfoViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.NewWorld.FactionInfoViewCell", 1, 0, "FactionInfoViewCell")
	TableViewSmoker:createView(self, "m_pTableView2", "game.NewWorld.FactionInfoViewCell", 1, 0, "FactionInfoViewCell")
	TableViewSmoker:createView(self, "m_pTableView3", "game.NewWorld.FactionInfoViewCell", 1, 0, "FactionInfoViewCell")
end

function FactionInfoViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionInfoViewNew_ui

