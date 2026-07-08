----------------------------
-- Author: Elex
-- Date: 2021-06-23 Wednesday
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
local CrownTopViewCell_ui = class("CrownTopViewCell_ui")

--#ui propertys


--#function
function CrownTopViewCell_ui:create(owner, viewType, paramTable)
	local ret = CrownTopViewCell_ui.new()
	CustomUtility:LoadUi("CrownTopViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownTopViewCell_ui:initLang()
end

function CrownTopViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownTopViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownTopViewCell_ui:onCrown1BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown1BtnClicked", pSender, event)
end

function CrownTopViewCell_ui:onCrown2BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown2BtnClicked", pSender, event)
end

function CrownTopViewCell_ui:onCrown3BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown3BtnClicked", pSender, event)
end

function CrownTopViewCell_ui:onCrown4BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown4BtnClicked", pSender, event)
end

function CrownTopViewCell_ui:onCrown5BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown5BtnClicked", pSender, event)
end

function CrownTopViewCell_ui:onClickResonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResonateBtn", pSender, event)
end

return CrownTopViewCell_ui

