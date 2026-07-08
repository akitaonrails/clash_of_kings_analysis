--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归招募 回归玩家界面                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerBeRecruitView = class("BackServerBeRecruitView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
 function BackServerBeRecruitView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    CCLoadSprite:doResourceByCommonIndex(1,true)
    CCLoadSprite:doResourceByCommonIndex(7,true)
    local view = BackServerBeRecruitView.new()
	Drequire("game.activity.backserver.recruit.BackServerBeRecruitView_ui"):create(view, 5)
	view:initView(data)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:initView(data)
    self.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()

    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "name")
    local des = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "para4")
    self.ui.m_titleLabel:setString( getLang(name) )
    self.ui.m_desLabel:setString( getLang(des) )
	self.ui.m_taskTitle:setString( getLang("365002") ) --365002=任务列表
	self.ui.m_bindTitle:setString(getLang("365003") ) --365003=我的好队友

    -- local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
	local img = CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png")  
	img:setAnchorPoint(0.5, 0.5)
	local txtSize = self.ui.m_inputBox:getContentSize()
	self.m_editBox = cc.EditBox:create( cc.size(txtSize.width, txtSize.height*0.8), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(self.ui.m_inputBox:getContentSize().width / 2,self.ui.m_inputBox:getContentSize().height / 2)
	self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
	self.m_editBox:setFontSize(16)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) 
	self.m_editBox:setPlaceHolder( getLang("365004") ) --365004=输入邀请码
	self.ui.m_inputBox:addChild( self.m_editBox )

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_closeBtn, getLang("10010047"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("164205"))

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)

	-- self:updateBindInfo()
	-- self:refreshList()
end

 --[[********************************************************************************************
 * updateBindInfo -- 更新头部绑定信息                                                             *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:updateBindInfo()
	--根据玩家是否存在绑定关系，显示不同节点
	if self.ctl.bindUserInfo then 
		self.ui.m_inputGroup:setVisible(false)
		self.ui.m_bindGroup:setVisible(true)

		self.ui.m_nameLabel:setString( self.ctl.bindUserInfo.name .."#"..self.ctl.bindUserInfo.sid )
		--玩家头像
		local headBg = CCLoadSprite:call("createSprite", "Activities_icon_frame1.png")
		headBg:setScale(0.7)
		self.ui.m_avatarNode:addChild( headBg )

		local info_pic      = self.ctl.bindUserInfo.pic
        local info_picVer   = tonumber(self.ctl.bindUserInfo.picVer) or 0
        local info_uid      = self.ctl.bindUserInfo.uid
        local info_picfraId = ""

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 50)
		self.ui.m_avatarNode:addChild( headIcon )
	else
		self.ui.m_inputGroup:setVisible(true)
		self.ui.m_bindGroup:setVisible(false)
	end
end

 --[[********************************************************************************************
 * onActiveClick -- 绑定邀请码                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:onActiveClick()
	if self.m_editBox:getText() == nil or self.m_editBox:getText() == "" or #self.m_editBox:getText() ~= 16 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("365005") ) --365005=请填写 有效邀请码
		return
	end

	self.ctl:bindPlayer( self.m_editBox:getText(), function()
		self:updateBindInfo()
		if self.m_editBox ~= nil then 
			self.m_editBox:removeFromParent()
		end
	end)
end

 --[[********************************************************************************************
 * refreshList -- 刷新奖励列表                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:refreshList()
	local data = self.ctl.tasks
	local ds = {}
	for _, v in pairs(data) do
		table.insert(ds, v )
	end

    table.sort( ds, function(a, b)
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)

	self.ui:setTableViewDataSource("m_list", ds)

	--需要针对当前星级的奖励进行判断，如果都领取过了，则一键领取按钮不能使用
	self.ui.m_getRewardBtn:setEnabled(false)
	for _, v in pairs(data) do
		if v.canget == "1" and v.geted == "0" then 
			self.ui.m_getRewardBtn:setEnabled(true)
			return
		end
	end
end

 --[[********************************************************************************************
 * onOnceGetRewardClick -- 一键领取                                                              *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:onOnceGetRewardClick()
	local data = self.ctl.tasks
	local rewardids = {}
	for _, v in pairs(data) do
		if v.geted == "0" and v.canget == "1" then 
			table.insert(rewardids, v.id)
		end
	end
    self.ctl:getReward(rewardids, 1, 1, true)
end

 --[[********************************************************************************************
 * onReturnClick -- 关闭界面                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:onReturnClick()
    self:call("closeSelf")
end

 --[[********************************************************************************************
 * getAllRewarded -- 当点击一键领取后，网络回调成功，通知调用此接口                                    *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:getAllRewarded()
    --一键领取了
	self:refreshList()
end


function BackServerBeRecruitView:onEnter()
    registerScriptObserver(self, self.getAllRewarded, "BACKSERVER_RECRUIT_GETREWARD_ONCE")
	self.ctl:getData(function()
		self:updateBindInfo()
        self:refreshList()
    end)
end

function BackServerBeRecruitView:onExit()
    unregisterScriptObserver(self, "BACKSERVER_RECRUIT_GETREWARD_ONCE")
end

 --[[********************************************************************************************
 * onHelpClick -- 弹出帮助信息面板                                                                *
 *                                                                                             *
 *=============================================================================================]]
function BackServerBeRecruitView:onHelpClick()
    local info = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "para5")  
    local params = {}
    params.title = getLang("138056")
    params.info = getLang(info)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BackServerBeRecruitView:onCloseClick()
    self:call("closeSelf")
end

function BackServerBeRecruitView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BackServerBeRecruitView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end
    
	if (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		self:call("closeSelf")
	end
end

return BackServerBeRecruitView