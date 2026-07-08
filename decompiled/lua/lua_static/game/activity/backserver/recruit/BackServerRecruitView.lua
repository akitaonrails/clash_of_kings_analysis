--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    回归招募 普通玩家界面                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerRecruitView = class("BackServerRecruitView", function( )
    return PopupBaseView:create()
end)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    CCLoadSprite:doResourceByCommonIndex(1,true)
    CCLoadSprite:doResourceByCommonIndex(7,true)
    local view = BackServerRecruitView.new()
	Drequire("game.activity.backserver.recruit.BackServerRecruitView_ui"):create(view, 5)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:initView()
    self.ctl = require("game.activity.backserver.recruit.BackServerRecruitController").getInstance()
    
    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "name")
    local des = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "para1")
    self.ui.m_titleLabel:setString( getLang(name) )
    self.ui.m_desLabel:setString( getLang(des) )
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_closeBtn, getLang("10010047"))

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

    -- self:refreshList()
end

 --[[********************************************************************************************
 * refreshList -- 从控制器中 获取 数据，并刷新列表                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:refreshList()
    self.ui.m_codeLabel:setString( self.ctl.code )
    local peopleN = 0
    for _, v in pairs(self.ctl.slot) do
        if v.userInfo ~= nil then 
            peopleN = peopleN + 1
        end
    end
    self.ui.m_peopleNum:setString( peopleN .. "/" .. #self.ctl.slot )
    self.ui:setTableViewDataSource("m_list", self.ctl.slot)
end

 --[[********************************************************************************************
 * onCopyCode -- 复制邀请码，并且弹出提示                                                          *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:onCopyCode()
    CCDeviceForLua:call("clipboardSetText", self.ui.m_codeLabel:getString())
    CCCommonUtilsForLua:call("flyHint", "", "",  getLang("365000")) --365000=邀请码已经复制啦 多语言
end

 --[[********************************************************************************************
 * onHelpClick -- 点击问号，弹出说明界面                                                           *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:onHelpClick()
    local info = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctl.actId, "desc")  
    local params = {}
    params.title = getLang("138056")
    params.info = getLang(info)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BackServerRecruitView:onEnter()
    registerScriptObserver(self, self.refreshList, "BACKSERVER_RECRUIT_UNBIND_PLAYER")
    self.ctl:getData(function()
        self:refreshList()
    end)
end

function BackServerRecruitView:onExit()
    unregisterScriptObserver(self, "BACKSERVER_RECRUIT_UNBIND_PLAYER")
end

 --[[********************************************************************************************
 * onCloseClick --                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function BackServerRecruitView:onCloseClick()
    self:call("closeSelf")
end

function BackServerRecruitView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BackServerRecruitView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end
    
	if (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
		self:call("closeSelf")
	end
end

return BackServerRecruitView