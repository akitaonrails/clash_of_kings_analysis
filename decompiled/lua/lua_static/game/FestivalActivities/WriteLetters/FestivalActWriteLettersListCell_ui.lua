----------------------------
-- Author: Elex
-- Date: 2019-11-28 Thursday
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
local FestivalActWriteLettersListCell_ui = class("FestivalActWriteLettersListCell_ui")

--#ui propertys


--#function
function FestivalActWriteLettersListCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWriteLettersListCell_ui.new()
	CustomUtility:LoadUi("FestivalActWriteLettersListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWriteLettersListCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnBackGift, "681375")
end

function FestivalActWriteLettersListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWriteLettersListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWriteLettersListCell_ui:onClickReturn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReturn", pSender, event)
end

return FestivalActWriteLettersListCell_ui

