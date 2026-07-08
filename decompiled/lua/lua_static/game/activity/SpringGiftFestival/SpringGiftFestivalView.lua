-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 主页面

local SpringGiftFestivalView = class('SpringGiftFestivalView', PopupBaseView)
function SpringGiftFestivalView:ctor()


    local winSize =GlobalDataCtr.getContentSizeByCokPayment(self)
	local path = "game.activity.SpringGiftFestival.SpringGiftFestivalView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,self,1,winSize,66,"m_rootNode")
    -- utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalView.ccbi",0,nil,true,
    -- {"onClickBtnFaq", "onSwitch1Click", "onSwitch2Click", "onSwitch3Click"})
    self:initView()
end

function SpringGiftFestivalView:initView()

    self.isMoreTable =  CCCommonUtilsForLua:isFunOpenByKey("SpringGiftEncoreTable_Open")
    
    self.ui.m_switchNode1:setVisible(self.isMoreTable)
    self.ui.m_switchNode2:setVisible(not self.isMoreTable)
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2,self.ui.m_content3}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getOptionData),
		handler(self,self.getShopData),
	--	handler(self,self.getSkinData),
	}

    
	local ld = self:getMgrIns():getLocalData()
	local d2 = ld and ld[1] or '9461574'
	local d3 = ld and ld[2] or '9461573'
    local d4 = ld and ld[3] or '9461581'
	self.m_switchNames = { }
    table.append(self.m_switchNames,{getLang(d2),getLang(d3),getLang(d4)})
 --   self.m_headDesTbl = { getLang('9461575'), getLang('9461580'), getLang('9461582') }
    self.m_headDesTbl = { getLang('9461575'), getLang('9461580')}

    
    if self.isMoreTable then 
        self.m_contentDatas[#self.m_contentDatas + 1] = handler(self,self.getSkinData)
        self.m_headDesTbl[#self.m_headDesTbl + 1] = getLang('9461582')
    end 

    self:setSwitch()
	self:getMgrIns():getInitViewEventEvent():add(self.updateView,self)
	self:getMgrIns():reqData()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
end

function SpringGiftFestivalView:updateView(tbl)
    self.m_data = tbl
    self:toggleIdx(1)
end

function SpringGiftFestivalView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
       -- touchGroup = {self.ui.m_switchBtn1, self.ui.m_switchBtn2, self.ui.m_switchBtn3}
      
       if self.isMoreTable then 
            touchGroup = {self.ui.m_switchBtn1, self.ui.m_switchBtn2, self.ui.m_switchBtn3}
       else 
            touchGroup = {self.ui.m_switchBtn4, self.ui.m_switchBtn5}
       end 
       
        for k,v in ipairs(touchGroup) do
            local labelName = 'm_switchLabel' .. k
            if not self.isMoreTable then 
                labelName = 'm_switchLabel' .. (k + 3)
            end 
            self.ui[labelName]:setString(self.m_switchNames[k])
        end
		self.m_touchGroup = touchGroup
    end
end

function SpringGiftFestivalView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
    self.m_curIdx = switchIdx
    for i,v in ipairs(self.m_contentNodes) do
        v:setVisible( i == switchIdx )
        local fontColor = i == switchIdx and cc.c3b(253,255,103) or cc.c3b(214,166,93)
        local labelName = 'm_switchLabel' .. i
        self.ui[labelName]:setColor(fontColor)
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		self.m_contentNodes[switchIdx]:addChild(content_node)
    end
    self:setBtnsEnabled(self.m_curIdx)

    self.ui.m_desInfoTxt:removeAllChildren()
    local noticeTxt = self.m_headDesTbl[self.m_curIdx]
    local dateLabel = IFHyperlinkText:call("create",noticeTxt,cc.size(620,0), true, false)
    if dateLabel then
        dateLabel:setAnchorPoint(cc.p(0.5, 0.5))
        self.ui.m_desInfoTxt:addChild(dateLabel)
    end
end

function SpringGiftFestivalView:setBtnsEnabled(idx)
    for k,v in ipairs(self.m_touchGroup) do
        local sprName = k == idx and 'SpringGiftFestival10.png' or 'SpringGiftFestival11.png'
        v:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", sprName), CCControlStateNormal);
    end
end

function SpringGiftFestivalView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalView:onCleanup()
	self:getMgrIns():getInitViewEventEvent():remove(self.updateView,self)
   
end

function SpringGiftFestivalView:onEnter()
    UIComponent:call("showPopupView", 1)
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461571"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self:updateTimer()
end

function SpringGiftFestivalView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function SpringGiftFestivalView:payFinished()
    self:getMgrIns():reqData(true)
end

function SpringGiftFestivalView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461583")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function SpringGiftFestivalView:onSwitch1Click()
    self:toggleIdx(1)
end

function SpringGiftFestivalView:onSwitch2Click()
    self:toggleIdx(2)
end

function SpringGiftFestivalView:onSwitch3Click()
    self:toggleIdx(3)
end

function SpringGiftFestivalView:getOptionData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function SpringGiftFestivalView:getShopData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function SpringGiftFestivalView:getSkinData(  )
	local v_sz = self.ui.m_content3:getContentSize()
	return {data = self.m_data and self.m_data.faceGiftInfo or {}, viewSize = v_sz}
end

function SpringGiftFestivalView:getContentRoottNames(  )
	return {
		"game.activity.SpringGiftFestival.SpringGiftFestivalOption",
        "game.activity.SpringGiftFestival.SpringGiftFestivalShop",
		"game.activity.SpringGiftFestival.SpringGiftFestivalSkin",
	}
end

function SpringGiftFestivalView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

return SpringGiftFestivalView