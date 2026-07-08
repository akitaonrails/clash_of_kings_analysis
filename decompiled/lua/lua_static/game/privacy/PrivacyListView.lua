local PrivacyListView = class("PrivacyListView", PopupBaseView)

local nodeSize = cc.size(120, 120)
local centerPos = ccp(nodeSize.width / 2, nodeSize.height / 2)

local PrivacyViewType = {
	Remove_Accout = 1,	--删除账号
	Setting_Clause = 2, --隐私政策与用户协议
	User_Agreement = 3, --用户协议
	Management_Regulations = 4, --游戏管理规章
	Personal_Information = 5, --个人信息处理
}

function PrivacyListView:create()
    local view = PrivacyListView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"InnerSettingView_lua.ccbi", 0,nil,true,{
		"onClickClose"}
	)
    view:initView()
    return view
end

function PrivacyListView:initView()
	registerTouchHandler(self)
    local tbl = {
		{_type = PrivacyViewType.Remove_Accout, _name = "52247482", pic = "icon_game-center.png", func = "onClickRemoveBtn"},
		{_type = PrivacyViewType.Setting_Clause, _name = "4001012", pic = "icon_clause.png", func = "onSettingClause"},
		{_type = PrivacyViewType.User_Agreement, _name = "4001009", pic = "icon_clause.png", func = "onUserAgreement"},
		{_type = PrivacyViewType.Management_Regulations, _name = "41599097", pic = "icon_clause.png", func = "onManagementRegulations"},
		{_type = PrivacyViewType.Personal_Information, _name = "112147", pic = "icon_clause.png", func = "onPersonalInformation"},
	}
	local posY = 0
	local index = 1
	local showSize = self.ui.m_listContainer:getContentSize()
	posY = showSize.height - nodeSize.height / 2 - 30
	for i, data in pairs(tbl) do
		if self:isShow(data._type) then
			local baseNode = self:createBtn(data)
			self.ui.m_listContainer:addChild(baseNode)
			baseNode:setPosition(cc.p((index - 1) * 160 + 80, posY))
			index = index + 1
			if index > 4 then
				index = 1
				posY = posY - nodeSize.height - 80
			end
		end
	end
	self.m_btnList = tbl
end

function PrivacyListView:isShow(type)
	local regCountry = PlayerInfoController:getRegCountry()
	if type == PrivacyViewType.Management_Regulations then
		local permitiCountry = luaXmlController:getPropByIdGroup("data_config", "gameserviceTerms_on", "k2")
		if string.isNilOrEmpty(permitiCountry) or string.isNilOrEmpty(regCountry) then
			return false
		end
		if permitiCountry == "all" then
			return true
		end
		local permitiCountryTbl = string.splitNSep(permitiCountry, '|,')
		if not table.isNilOrEmpty(permitiCountryTbl) then
			for _,v in ipairs(permitiCountryTbl) do
				if v and #v == 2 and v[1] == regCountry then
					return true
				end
			end
		end 
		return false
	elseif type == PrivacyViewType.Personal_Information then
		local isEU = cc.UserDefault:getInstance():getStringForKey("user_EU_commit", "")
		return "EU" == isEU or regCountry == "US" or regCountry == "UK" or regCountry == "CA" or regCountry == "GB"
			or regCountry == "us" or regCountry == "uk" or regCountry == "ca" or regCountry == "GB"
	end
	return true
end

function PrivacyListView:createBtn(data)
	local baseNode = cc.Node:create()
	baseNode:setAnchorPoint(cc.p(0.5, 0.5))
	data.baseNode = baseNode
	baseNode:setUseTouchScale(true)
	baseNode:setContentSize(nodeSize)
	local bg = CCLoadSprite:createSprite("icon_kuang.png")
	bg:setPosition(centerPos)
	baseNode:addChild(bg)

	local nameLabel = cc.Label:create()
	baseNode:addChild(nameLabel)
	nameLabel:setColor(cc.BLACK)
	nameLabel:setSystemFontSize(20)
	nameLabel:setAnchorPoint(ccp(0.5, 1))
	nameLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	nameLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	nameLabel:setPosition(cc.p(centerPos.x, -10))
	nameLabel:setString(getLang(data._name))
	nameLabel:setDimensions(nodeSize.width + 35, 0)
    
	local icon = CCLoadSprite:createSprite(data.pic)
	icon:setPosition(centerPos)
	baseNode:addChild(icon)
	return baseNode
end

function PrivacyListView:onEnter()
	self:setTitleName(getLang("52247481"))
end

function PrivacyListView:onExit()
end

function PrivacyListView:onTouchBegan( x, y )
	for i, data in pairs(self.m_btnList) do
		if isTouchInsideVis(data.baseNode, x, y) then
            self.touchPoint = ccp(x, y)
			self.touchIndex = i
            data.baseNode:setTouchScaled(true)
            return true
        end
    end
    return false
end

function PrivacyListView:onTouchEnded( x, y )
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
		if self.touchIndex and self.m_btnList[self.touchIndex] then
			self.m_btnList[self.touchIndex].baseNode:setTouchScaled(false)
		end
		self.touchIndex = nil
		return 
	end

	if self.touchIndex and self.m_btnList[self.touchIndex] then
		local data = self.m_btnList[self.touchIndex]
		data.baseNode:setTouchScaled(false)
		self.touchIndex = nil
		self[data.func](data)
		
		return
	end
end

function PrivacyListView:onClickRemoveBtn(data)
	dump("onClickRemoveBtn")
	local view = Drequire("game.privacy.PrivacyRemoveAccountView"):create()
    PopupViewController:addPopupInView(view)
end

function PrivacyListView:onSettingClause()
	local analyticID = GlobalData:call("shared"):getProperty("analyticID")
	if analyticID == "cn_huawei" or analyticID == "tencent" then
    	FaqHelper:call("getInstance"):call("showSingleFAQ", "45212")
	else
		FaqHelper:call("getInstance"):call("showSingleFAQ", "45321")
	end
end

function PrivacyListView:onUserAgreement()
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45322")
end

function PrivacyListView:onManagementRegulations()
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45324")
end

function PrivacyListView:onPersonalInformation()
	FaqHelper:call("getInstance"):call("showFAQSection", "45327")
end

return PrivacyListView

