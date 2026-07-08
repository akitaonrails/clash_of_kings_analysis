-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 主页面

local ScoreMallView = class('ScoreMallView', PopupBaseView)

function ScoreMallView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallView.ccbi",0,nil,true,
    {"onClickBtnFaq"})
	self:initView()
end

function ScoreMallView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallView:initView()
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getSignInData),
		handler(self,self.getShopData),
	}
	self.m_switchNames = { }
	-- 380002=特权好礼
	-- 380003=积分好礼
    table.append(self.m_switchNames,{getLang('380002'),getLang('380003')})

    self:getMgrIns():getEvent('refreshView'):add(self.updateView,self)
	self.shopCtl = self:getMgrIns():getShopCtl()

    return true
end

function ScoreMallView:onShopData()
	local infoData = self.shopCtl:getLastInfoRespData()
	if not table.isNilOrEmpty( infoData ) then
		self:getMgrIns():parseData(infoData)
	end
end

-- 更新界面
function ScoreMallView:updateView(data)
	if table.isNilOrEmpty( data ) then
		return
	end
	self.m_data = data
	self:setSwitch()
end

function ScoreMallView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="ScoreMallViewKey"},handler(self,self.toggleIdx))
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
		self:resetSwtichLabelColor(1)
	end
end

function ScoreMallView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self:resetSwtichLabelColor(switchIdx)
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
		if content and content.onSwitchChanged then
			content:onSwitchChanged(i == switchIdx)
		end
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end

function ScoreMallView:resetSwtichLabelColor(switchIdx)
	if self.m_touchGroup then
		local btns = self.m_touchGroup.m_btns
		for k,v in ipairs(btns) do
			local color = k == switchIdx and cc.c3b(255,255,255) or cc.c3b(144,144,144)
			v.m_btnTxt:setColor(color)
		end
	end
end

function ScoreMallView:getContentRoottNames(  )
	return {
        "game.ScoreMall.ScoreMallSignIn",
		"game.ScoreMall.ScoreMallShop",
	}
end

function ScoreMallView:getSignInData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {viewSize = v_sz, data = self.m_data}
end

function ScoreMallView:getShopData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {viewSize = v_sz, data = self.m_data}
end

function ScoreMallView:onCleanup()
    self:getMgrIns():getEvent('refreshView'):remove(self.updateView,self)
end

function ScoreMallView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("380001"))
    registerScriptObserver(self, self.onShopData, self.shopCtl.m_getShopItemnotifyKey)
    self.shopCtl:getSellItem()
end

function ScoreMallView:onExit()
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
end

function ScoreMallView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("380028")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return ScoreMallView