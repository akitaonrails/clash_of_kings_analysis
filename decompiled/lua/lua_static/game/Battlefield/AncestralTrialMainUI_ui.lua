----------------------------
-- Author: Elex
-- Date: 2021-09-24 Friday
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
local AncestralTrialMainUI_ui = class("AncestralTrialMainUI_ui")

--#ui propertys


--#function
function AncestralTrialMainUI_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialMainUI_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("BattlefieldAncestralUIView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestralTrialMainUI_ui:initLang()
end

function AncestralTrialMainUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialMainUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialMainUI_ui:onClickBtnQuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnQuit", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHelp", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnTop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTop", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap0(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap0", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap1", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap2", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap3", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap4", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap5", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap6", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap7(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap7", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMiniMap8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMiniMap8", pSender, event)
end

function AncestralTrialMainUI_ui:onClickNodeList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNodeList", pSender, event)
end

function AncestralTrialMainUI_ui:onControlButton70(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton70", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnMail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMail", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnWatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnWatch", pSender, event)
end

function AncestralTrialMainUI_ui:onClickBtnBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuff", pSender, event)
end

function AncestralTrialMainUI_ui:initTableView()
	TableViewSmoker:createView(self, "m_teamListView", "game.Battlefield.AncestralTrialTeamCell", 1, 5, "BattlefieldAncestralTeamCell")
end

function AncestralTrialMainUI_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestralTrialMainUI_ui

