----------------------------
-- Author: Elex
-- Date: 2021-05-28 Friday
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
local HeroXLView_ui = class("HeroXLView_ui")

--#ui propertys


--#function
function HeroXLView_ui:create(owner, viewType, paramTable)
	local ret = HeroXLView_ui.new()
	CustomUtility:LoadUi("HeroPropertyLayerXLForLua_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroXLView_ui:initLang()
	LabelSmoker:setText(self.txt_btnGoldName, "169778")
	LabelSmoker:setText(self.txt_btnGoldName_10, "9400933")
	LabelSmoker:setText(self.m_pLabelTTF12, "115035")
	LabelSmoker:setText(self.txt_title, "169775")
	LabelSmoker:setText(self.txt_XL_title1, "169774")
	LabelSmoker:setText(self.txt_XL_title2, "169781")
	ButtonSmoker:setText(self.btn_XL, "169774")
	ButtonSmoker:setText(self.btn_SX, "169635")
	MarqueeSmoker:setText(self.txt_btnFragmentName, "169779")
end

function HeroXLView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroXLView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroXLView_ui:onXLClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onXLClick", pSender, event)
end

function HeroXLView_ui:onSXClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSXClick", pSender, event)
end

function HeroXLView_ui:onClickBtnGoldRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoldRefresh", pSender, event)
end

function HeroXLView_ui:onClickBtnSingle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSingle", pSender, event)
end

function HeroXLView_ui:onClickBtn10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn10", pSender, event)
end

function HeroXLView_ui:onBackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackClick", pSender, event)
end

function HeroXLView_ui:onClickBtnGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoods", pSender, event)
end

function HeroXLView_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function HeroXLView_ui:onClickBtnGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoods", pSender, event)
end

function HeroXLView_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function HeroXLView_ui:onClickBtnGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoods", pSender, event)
end

function HeroXLView_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

function HeroXLView_ui:onClickRateInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRateInfo", pSender, event)
end

return HeroXLView_ui

