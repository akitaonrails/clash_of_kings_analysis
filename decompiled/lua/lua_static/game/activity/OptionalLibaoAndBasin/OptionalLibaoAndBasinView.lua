-- @Author:zhaibin 
-- @Date: 2021-08-26
-- @Description: 自选礼包和转盘界面

local OptionalLibaoAndBasinView = class("OptionalLibaoAndBasinView", PopupBaseView)

function OptionalLibaoAndBasinView:ctor(tab_idx)

	local winSize = GlobalDataCtr.getContentSizeByCokPayment(self)
	local path = "game.activity.OptionalLibaoAndBasin.OptionalLibaoAndBasinView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,self,1,winSize,66,"m_rootNode")

	
    self:initView(tab_idx)
end

function OptionalLibaoAndBasinView:initView(tab_idx)
	CCLoadSprite:call("loadDynamicResourceByName", "ChristmasGift_face")
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1, self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}

	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()

	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getLibaoData),
		handler(self,self.getBasinData),
	}

    self.m_libaoTabIndex = tab_idx or  1
	local ld,id = self:getMgrIns():getLocalData()
	local d2 = ld and ld[1] or '9461526'
	local d3 = ld and ld[2] or '9461527'
	self.m_switchNames = { }
    table.append(self.m_switchNames,{getLang(d2),getLang(d3)})
    self:updateView()
	self:toggleIdx(self.m_libaoTabIndex);

	
    return true
end

function OptionalLibaoAndBasinView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.OptionalLibaoAndBasin.OptionalLibaoAndBasinMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

-- 更新界面
function OptionalLibaoAndBasinView:updateView()
    self:setSwitch()
	self.m_touchGroup:highLight(self.m_libaoTabIndex)
	self:refreshRedDot()
end

function OptionalLibaoAndBasinView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="OptionalLibaoAndBasin"},handler(self,self.toggleIdx))
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function OptionalLibaoAndBasinView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
		if content and content.onSwitchChanged then
			content:onSwitchChanged(i == switchIdx)
		end
	end
	self.ui.m_touchBtn:setVisible(switchIdx ~= self.m_libaoTabIndex)
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end


function OptionalLibaoAndBasinView:setToggleIdx( switchIdx )
	self:toggleIdx(switchIdx)
	self.m_touchGroup:highLight(switchIdx)
end


function OptionalLibaoAndBasinView:getContentRoottNames(  )
	return {
		"game.activity.OptionalLibaoAndBasin.OptionalLibaoLayer",
        "game.activity.OptionalLibaoAndBasin.CulturalBasinLayer",
	}
end

function OptionalLibaoAndBasinView:refreshRedDot(  )
	local btns = self.m_touchGroup:getBtns()
end

function OptionalLibaoAndBasinView:getLibaoData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {data = self.m_data, viewSize = v_sz, mgrIns = self:getMgrIns()}
end

function OptionalLibaoAndBasinView:getBasinData( )
	local v_sz = self.ui.m_content1:getContentSize()
	return {data = self:getMgrIns().m_BasinData,
	 viewSize = v_sz,
	 mgrIns = self:getMgrIns()}
end

function OptionalLibaoAndBasinView:onCleanup()

end

function OptionalLibaoAndBasinView:onEnter()
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461680"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function OptionalLibaoAndBasinView:onExit()

end

function OptionalLibaoAndBasinView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461682")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return OptionalLibaoAndBasinView