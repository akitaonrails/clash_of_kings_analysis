----------------------------
-- Author: Elex
-- Date: 2022-03-21 Monday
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
local SignGiftActRewardCell_ui = class("SignGiftActRewardCell_ui")

--#ui propertys


--#function
function SignGiftActRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SignGiftActRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SignGiftActRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SignGiftActRewardCell_ui:initLang()
end

function SignGiftActRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SignGiftActRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SignGiftActRewardCell_ui

