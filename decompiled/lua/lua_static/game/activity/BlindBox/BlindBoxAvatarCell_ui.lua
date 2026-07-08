----------------------------
-- Author: Elex
-- Date: 2022-02-18 Friday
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
local BlindBoxAvatarCell_ui = class("BlindBoxAvatarCell_ui")

--#ui propertys


--#function
function BlindBoxAvatarCell_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxAvatarCell_ui.new()
	CustomUtility:LoadUi("BlindBoxAvatarCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxAvatarCell_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "9461766")
	ButtonSmoker:setText(self.m_btnGuess, "9461758")
end

function BlindBoxAvatarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxAvatarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxAvatarCell_ui:onClickBtnGuess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGuess", pSender, event)
end

return BlindBoxAvatarCell_ui

