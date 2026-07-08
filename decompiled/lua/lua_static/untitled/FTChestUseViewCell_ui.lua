----------------------------
-- Author: Elex
-- Date: 2024-05-27 Monday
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
local FTChestUseViewCell_ui = class("FTChestUseViewCell_ui")

--#ui propertys


--#function
function FTChestUseViewCell_ui:create(owner, viewType, paramTable)
	local ret = FTChestUseViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTChestUseViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTChestUseViewCell_ui:initLang()
end

function FTChestUseViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTChestUseViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTChestUseViewCell_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

function FTChestUseViewCell_ui:onClickBadge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBadge", pSender, event)
end

return FTChestUseViewCell_ui

