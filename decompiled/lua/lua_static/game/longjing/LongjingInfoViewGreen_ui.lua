----------------------------
-- Author: Elex
-- Date: 2023-09-18 Monday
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
local LongjingInfoViewGreen_ui = class("LongjingInfoViewGreen_ui")

--#ui propertys


--#function
function LongjingInfoViewGreen_ui:create(owner, viewType, paramTable)
	local ret = LongjingInfoViewGreen_ui.new()
	CustomUtility:LoadUi("LongjingInfoViewGreen.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LongjingInfoViewGreen_ui:initLang()
	LabelSmoker:setText(self.m_msg2Label, "119056")
	LabelSmoker:setText(self.m_nameLabel, "119051")
	LabelSmoker:setText(self.m_resonatedLabel, "130088")
	ButtonSmoker:setText(self.m_meltBtn, "111692")
	ButtonSmoker:setText(self.m_initateBtn, "162012")
end

function LongjingInfoViewGreen_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongjingInfoViewGreen_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LongjingInfoViewGreen_ui:onClickMeltBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMeltBtn", pSender, event)
end

function LongjingInfoViewGreen_ui:onClickEquipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipBtn", pSender, event)
end

function LongjingInfoViewGreen_ui:onClickInitateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInitateBtn", pSender, event)
end

function LongjingInfoViewGreen_ui:initTableView()
	TableViewSmoker:createView(self, "m_propList", "game.longjing.LongjingInfoLabelCell", 1, 8, "LongjingInfoLabelCell")
end

function LongjingInfoViewGreen_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LongjingInfoViewGreen_ui

