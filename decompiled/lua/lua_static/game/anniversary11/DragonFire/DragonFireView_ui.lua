----------------------------
-- Author: Elex
-- Date: 2026-06-01 Monday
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
local DragonFireView_ui = class("DragonFireView_ui")

--#ui propertys


--#function
function DragonFireView_ui:create(owner, viewType, paramTable)
	local ret = DragonFireView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonFireView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFireView_ui:initLang()
end

function DragonFireView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFireView_ui:onBtnTipsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTipsClick", pSender, event)
end

function DragonFireView_ui:onBtnAllianceSupportClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAllianceSupportClick", pSender, event)
end

function DragonFireView_ui:onBtnProgressRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnProgressRewardClick", pSender, event)
end

function DragonFireView_ui:onBtnSkipAniClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSkipAniClick", pSender, event)
end

function DragonFireView_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

function DragonFireView_ui:onBtnOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOneClick", pSender, event)
end

function DragonFireView_ui:onBtnTenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTenClick", pSender, event)
end

return DragonFireView_ui

