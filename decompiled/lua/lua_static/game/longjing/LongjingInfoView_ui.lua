----------------------------
-- Author: Elex
-- Date: 2023-10-17 Tuesday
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
local LongjingInfoView_ui = class("LongjingInfoView_ui")

--#ui propertys


--#function
function LongjingInfoView_ui:create(owner, viewType, paramTable)
	local ret = LongjingInfoView_ui.new()
	CustomUtility:LoadUi("LongjingInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LongjingInfoView_ui:initLang()
	LabelSmoker:setText(self.m_msg2Label, "119056")
	LabelSmoker:setText(self.m_nameLabel, "119051")
	LabelSmoker:setText(self.m_resonatedLabel, "130088")
	ButtonSmoker:setText(self.m_meltBtn, "111692")
	ButtonSmoker:setText(self.m_initateBtn, "162012")
end

function LongjingInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongjingInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LongjingInfoView_ui:onClickMeltBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMeltBtn", pSender, event)
end

function LongjingInfoView_ui:onClickEquipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipBtn", pSender, event)
end

function LongjingInfoView_ui:onClickInitateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInitateBtn", pSender, event)
end

function LongjingInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propList", "game.longjing.LongjingInfoLabelCell", 1, 7, "LongjingInfoLabelCell")
end

function LongjingInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LongjingInfoView_ui

