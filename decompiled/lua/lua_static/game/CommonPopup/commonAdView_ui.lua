----------------------------
-- Author: Elex
-- Date: 2022-08-05 Friday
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
local commonAdView_ui = class("commonAdView_ui")

--#ui propertys


--#function
function commonAdView_ui:create(owner, viewType, paramTable)
	local ret = commonAdView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("commonAdView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function commonAdView_ui:initLang()
	LabelSmoker:setText(self.m_labelDes2, "663556")
	LabelSmoker:setText(self.m_labelTime, "3200147")
end

function commonAdView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function commonAdView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function commonAdView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return commonAdView_ui

