----------------------------
-- Author: Elex
-- Date: 2021-07-05 Monday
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
local NCTaskCell_ui = class("NCTaskCell_ui")

--#ui propertys


--#function
function NCTaskCell_ui:create(owner, viewType, paramTable)
	local ret = NCTaskCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NCTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCTaskCell_ui:initLang()
	ButtonSmoker:setText(self.m_rwdBtn, "52226963")
	ButtonSmoker:setText(self.m_gotoBtn, "52226965")
end

function NCTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCTaskCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function NCTaskCell_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return NCTaskCell_ui

