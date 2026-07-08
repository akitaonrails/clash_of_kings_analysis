----------------------------
-- Author: Elex
-- Date: 2026-05-20 Wednesday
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
local SelectedGiftCell_ui = class("SelectedGiftCell_ui")

--#ui propertys


--#function
function SelectedGiftCell_ui:create(owner, viewType, paramTable)
	local ret = SelectedGiftCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SelectedGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SelectedGiftCell_ui:initLang()
end

function SelectedGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectedGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SelectedGiftCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function SelectedGiftCell_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

return SelectedGiftCell_ui

