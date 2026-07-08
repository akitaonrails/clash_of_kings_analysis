----------------------------
-- Author: Elex
-- Date: 2021-06-16 Wednesday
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
local WishTreeTipView_ui = class("WishTreeTipView_ui")

--#ui propertys


--#function
function WishTreeTipView_ui:create(owner, viewType, paramTable)
	local ret = WishTreeTipView_ui.new()
	CustomUtility:LoadUi("WishTreeTipView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WishTreeTipView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "380205")
	LabelSmoker:setText(self.m_lbText1, "52145711")
	LabelSmoker:setText(self.m_lbText2, "52145711")
	LabelSmoker:setText(self.m_lbText3, "52145711")
	LabelSmoker:setText(self.m_lbText4, "380209")
	ButtonSmoker:setText(self.m_btnGet, "164234")
end

function WishTreeTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WishTreeTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WishTreeTipView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function WishTreeTipView_ui:onClickReturnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReturnReward", pSender, event)
end

return WishTreeTipView_ui

