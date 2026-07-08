----------------------------
-- Author: Elex
-- Date: 2019-08-26 Monday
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
local CommonRankPopupView_ui = class("CommonRankPopupView_ui")

--#ui propertys


--#function
function CommonRankPopupView_ui:create(owner, viewType, paramTable)
	local ret = CommonRankPopupView_ui.new()
	CustomUtility:LoadUi("CommonRankPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CommonRankPopupView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "108100")
end

function CommonRankPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommonRankPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CommonRankPopupView_ui

