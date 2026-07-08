-- 列王资讯界面
local AssociationNewView = class("AssociationNewView",
	function()
		return PopupBaseView:create()
	end
)
AssociationNewView.__index = AssociationNewView

function AssociationNewView:create()
	local view = AssociationNewView.new()
	Drequire("game.association.AssociationNewView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AssociationNewView:initView()
    self.ancCtrl = require("game.association.AssociationNewController").getInstance()
	self.leftTime = 0
	self.ui.m_btnInfo:setVisible(true)
	self:getData()
	
	return true
end

function AssociationNewView:sendCmdGetInfo()
    self.ancCtrl:requestBindInfoData()
end

function AssociationNewView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.getData, "MsgAssociationBindMailCommand")
    registerScriptObserver(self, self.updateView, "MsgAssociationInfoCommand")
	registerScriptObserver(self, self.showRewardData, "MsgGetBindReward")
	registerScriptObserver(self, self.onClickChooseTelBtn, "MsgHideChoosePhoneNode")
	registerScriptObserver(self, self.setChoosePhoneZone, "MsgChoosePhoneZoonCell")
	registerScriptObserver(self, self.startCd, "MsgAssociationSendCodeCommand")
	registerScriptObserver(self, self.getData, "MsgAssociationReChooseCommand")
	registerScriptObserver(self, self.getData, "MsgAssociationBindPhoneCommand")
	registerScriptObserver(self, self.getData, "MsgAssociationUnBindMailCommand")
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function AssociationNewView:onExit()
	unregisterScriptObserver(self, "MsgAssociationBindMailCommand")
    unregisterScriptObserver(self, "MsgAssociationInfoCommand")
	unregisterScriptObserver(self, "MsgGetBindReward")
	unregisterScriptObserver(self, "MsgHideChoosePhoneNode")
	unregisterScriptObserver(self, "MsgChoosePhoneZoonCell")
	unregisterScriptObserver(self, "MsgAssociationSendCodeCommand")
	unregisterScriptObserver(self, "MsgAssociationReChooseCommand")
	unregisterScriptObserver(self, "MsgAssociationBindPhoneCommand")
	unregisterScriptObserver(self, "MsgAssociationUnBindMailCommand")
	
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function AssociationNewView:getData()
	self.bind = self.ancCtrl:getBindStatus()
	self:sendCmdGetInfo()
end

function AssociationNewView:updateView(params)
    local tbl = dictToLuaTable(params)
	-- dump(tbl, "AssociationNewView:updateView", 10)
	self.ui.m_nodeUnBind:setVisible(not self.bind)
    self.ui.m_nodeBinded:setVisible(self.bind)
	if self.bind then
		self:showBindedView(tbl)
	else
		self:showUnBindView(tbl)
	end
end

function AssociationNewView:showUnBindView(tbl)
	self.rewardID = tbl.rewardID or "" 
	self.m_editBox1 = self.ancCtrl:initEditBox(self.ui.m_editNode1, 2)
	self.m_editBox2 = self.ancCtrl:initEditBox(self.ui.m_editNode2, 1)
	self.m_editBox3 = self.ancCtrl:initEditBox(self.ui.m_editNode3, 1)
	for k=1, 4 do 
		self.ui["m_lblStar" .. k]:setString("*")
	end
	self.isChooseRule = false
	self.chooseFavorite = ""

	local hasGetRewd = atoi(tbl.bindTimes) > 0
	self.ui.m_lblTitle1:setVisible(not hasGetRewd)
	local tempStr = "<s 18><c ecdcaaff>" .. getLang("9201335") .. "<c 00ff00ff>" .. getLang("9201384")
	self:setTitle1Txt(tempStr, self.ui.m_lblTitle1, hasGetRewd)

	if #self.ancCtrl.rewardData > 0 then
		self:showRewardData()
	else
		self.ancCtrl:showRewardView(self.rewardID)
	end
	self:setUserRule()
	self:showUnBindFavoriteList(tbl)
end

function AssociationNewView:setTitle1Txt(str, lbl, hasGetRewd)
	if not hasGetRewd then
		return
	end
	local text = IFHyperlinkText:call("create",str,cc.size(600,0),true,false)
	local parent = lbl:getParent()
	text:setPosition(lbl:getPosition())
	parent:addChild(text)
end

function AssociationNewView:showBindedView(tbl)
	if tbl then
		self.ui.m_lblBindInfo1:setString(tbl.email or "")
		self.ui.m_lblBindInfo2:setString(tbl.phone or "")
		self.ui.m_cancelSubscribe:setVisible(true)
		self.ui.m_btnBindTel:setVisible(false)
		if tbl.phone and tbl.phone ~= "" then
			self.ui.m_cancelSubscribe:setPositionX(0)
		else
			self.ui.m_cancelSubscribe:setPositionX(-140)
			self.ui.m_btnBindTel:setVisible(true)
		end
	end
    self:showBindFavoriteList(tbl)
end

-- 显示奖励
function AssociationNewView:showRewardData()
	if #self.ancCtrl.rewardData > 0 then
		if self.ui.m_listRewardTableView and self.offset then
            self.offset = self.ui.m_listRewardTableView:getContentOffset()
        end
    
        self.ui:setTableViewDataSource("m_listRewardTableView", self.ancCtrl.rewardData)
        
        if self.offset then
            self.ui.m_listRewardTableView:setContentOffset(self.offset)
        else
            self.offset = self.ui.m_listRewardTableView:getContentOffset()
        end
    else
        self.ui:setTableViewDataSource("m_listRewardTableView", {})
    end
end

-- 用户协议
function AssociationNewView:setUserRule()
	local x, y = self.ui.m_lblUserDes:getPosition()
    local anchor = self.ui.m_lblUserDes:getAnchorPoint()
    local parent = self.ui.m_lblUserDes:getParent()
    local hyperText = "<s 18><c ecdcaaff><h " .. getLang("9201340") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), false)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
    parent:addChild(pLabel)
	
	local function onRegisterHyper() self:showUserRule() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

function AssociationNewView:startCd(params)
	local tbl = dictToLuaTable(params)
	if tbl.type == "1" then 
		self.leftTime = tonumber(tbl.sendOutTime) or 30
		self:updateTime(1)
	end
end

function AssociationNewView:updateTime(t)
	if self.leftTime > 0 then
		self.ui.m_btnSendCode:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSendCode, getLang("9201352", self.leftTime))
	else
		self.ui.m_btnSendCode:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSendCode, getLang("9201351"))
	end
	self.leftTime = self.leftTime - 1
end

function AssociationNewView:showUnBindFavoriteList(tbl)
	self.ancCtrl:setChooseItemInfo(tbl.informationList or "", "")
	self.itemTbl = self.ancCtrl.favoriteItem or {}
	for k=1, #self.itemTbl do
		self.itemTbl[k].type = 0
		self.itemTbl[k].fn = function ()
			self.itemTbl[k].isChoose = 1 - self.itemTbl[k].isChoose
		end
	end
    self.ui:setTableViewDataSource("m_listTableView1", self.itemTbl)
end

function AssociationNewView:showBindFavoriteList(tbl)
	self.ancCtrl:setChooseItemInfo(tbl.informationList or "", tbl.information or "")
	self.itemTbl = self.ancCtrl.favoriteItem or {}
	for k=1, #self.itemTbl do
		self.itemTbl[k].type = 1
	end
    self.ui:setTableViewDataSource("m_listTableView2", self.itemTbl)
end

function AssociationNewView:setChoosePhoneZone(dict)
	local tbl = dictToLuaTable(dict)
	self.ui.m_lblInputDes4:setString(tbl.ph or "")
end

function AssociationNewView:onClickBtnBack()
	self:call("closeSelf")
end

function AssociationNewView:onClickSendCodeBtn()
	if self.m_editBox1 and self.m_editBox1:getText() ~= "" then
		self.ancCtrl:requestSendCode({email=self.m_editBox1:getText(), type=1})
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201330"))
	end
end

function AssociationNewView:onClickChooseTelBtn()
	self.ui.m_nodePhoneChoose:setVisible(not self.ui.m_nodePhoneChoose:isVisible())
	self.ui.m_btnBlock:setVisible(self.ui.m_nodePhoneChoose:isVisible())
	if self.ui.m_nodePhoneChoose:isVisible() == true then
		if self.ui.m_nodePhoneChoose:getChildByTag(20200611) == nil then
			local phNode = Drequire("game.association.AssociationChoosePhoneZoneNode"):create(cc.size(120,360))
			self.ui.m_nodePhoneChoose:addChild(phNode)
			phNode:setTag(20200611)
		end
	end
end

function AssociationNewView:onClickUserRuleBtn()
	if self.ui.m_nodePhoneChoose:isVisible() then
		return
	end
	self.isChooseRule = not self.isChooseRule
	self.ui.m_sprYes:setVisible(self.isChooseRule)
end

function AssociationNewView:showUserRule()
	LuaController:call("showFAQ","45212")
end

function AssociationNewView:onClickChooseBtn()
	self:getChooseFavoriteStr()
	if (self.m_editBox1 and self.m_editBox1:getText() == "")
	 or (self.m_editBox2 and self.m_editBox2:getText() == "") 
	 or (not self.isChooseRule)
	 or (self.chooseFavorite == "" )then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201325"))
	else
		local params = {
			email = self.m_editBox1:getText(),
			phone = self.m_editBox3:getText(),
			code = self.m_editBox2:getText(),
			information = self.chooseFavorite
		}
		self.ancCtrl:requestBindMail(params)
	end	
end

function AssociationNewView:getChooseFavoriteStr()
	self.chooseFavorite = ""
	for k=1, #self.itemTbl do
		if self.itemTbl[k].isChoose == 1 then
			if self.chooseFavorite ~= "" then
				self.chooseFavorite = string.format("%s%s%s", self.chooseFavorite, "|", self.itemTbl[k].itemDialog)
			else
				self.chooseFavorite = self.itemTbl[k].itemDialog
			end
		end
	end
end

function AssociationNewView:onClickCancelSubscribeBtn()
	local function confirmFunc()
		local view = Drequire("game.association.AssociationConfirmView"):create({type=1})
		PopupViewController:addPopupView(view)
	end
	
	local dia = YesNoDialog:show(getLang("9201355"), confirmFunc)
	dia:call("showCancelButton")
end

function AssociationNewView:onClickBindTelBtn()
	local view = Drequire("game.association.AssociationConfirmView"):create({type=3})
	PopupViewController:addPopupView(view)
end

function AssociationNewView:onClickReChooseBtn()
	local view = Drequire("game.association.AssociationChangeFavoriteActView"):create()
	PopupViewController:addPopupView(view)
end

function AssociationNewView:onBtnInfo()
	local params = {}
	params.title = getLang("681820")
	params.info = getLang("9201333") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return AssociationNewView
