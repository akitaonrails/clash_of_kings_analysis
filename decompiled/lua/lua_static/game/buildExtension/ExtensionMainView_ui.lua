----------------------------
-- Author: Elex
-- Date: 2021-08-25 Wednesday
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
local ExtensionMainView_ui = class("ExtensionMainView_ui")

--#ui propertys


--#function
function ExtensionMainView_ui:create(owner, viewType, paramTable)
	local ret = ExtensionMainView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ExtensionMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ExtensionMainView_ui:initLang()
	LabelSmoker:setText(self.m_nextLabel, "102176")
	LabelSmoker:setText(self.m_limitLabel, "102130")
	LabelSmoker:setText(self.m_pLabelTTF62, "194012")
	LabelSmoker:setText(self.m_progressNameLabel, "160022")
	LabelSmoker:setText(self.m_btnMsgLabel, "4249163")
	LabelSmoker:setText(self.m_upBtnMsgLabel, "194000")
	LabelSmoker:setText(self.m_goldSpeedNeed, "4249163")
	LabelSmoker:setText(self.m_speedBtnLabel, "104903")
end

function ExtensionMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExtensionMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExtensionMainView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function ExtensionMainView_ui:onClickResBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResBtn1", pSender, event)
end

function ExtensionMainView_ui:onClickResBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResBtn2", pSender, event)
end

function ExtensionMainView_ui:onClickResBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResBtn3", pSender, event)
end

function ExtensionMainView_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function ExtensionMainView_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function ExtensionMainView_ui:onInstantClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInstantClick", pSender, event)
end

function ExtensionMainView_ui:onCreateOrUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCreateOrUpClick", pSender, event)
end

function ExtensionMainView_ui:onClickGoldSpeed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoldSpeed", pSender, event)
end

function ExtensionMainView_ui:onClickSpeedUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpeedUp", pSender, event)
end

function ExtensionMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_limitTbl", "game.buildExtension.ExtensionLimitCell", 1, 7, "ExtensionLimitCell")
end

function ExtensionMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ExtensionMainView_ui

