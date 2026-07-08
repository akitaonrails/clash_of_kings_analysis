--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                             GM界面                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ScriptGuideGMView = class("ScriptGuideGMView", PopupBaseView)

--[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:create()
    local view = ScriptGuideGMView.new()
    Drequire("game.VisualStorySystem.ScriptGuideGMView_ui"):create(view)
    if view:initView() then return view end
end

--[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:initView()
    self:call("setModelLayerOpacity", 0)

    CCCommonUtilsForLua:setButtonTitle( self.ui.m_playBtn, "执行脚本")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_gotoBtn, "标示内城位置")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_dataBtn, "查看数据")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_upBtn, "上")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_downBtn, "下")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_leftBtn, "左")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_rightBtn, "右")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_uiBtn, "查看UI")
    CCCommonUtilsForLua:setButtonTitle( self.ui.m_closeBtn, "关闭")

    --事件id 或者 event
    local img = CCLoadSprite:call("createScale9Sprite", "Mail_frame01.png")  
	img:setAnchorPoint(0.5, 0.5)
	
    self.m_editBox = cc.EditBox:create( cc.size(350, 50), img)  --输入框尺寸，背景图片
	self.m_editBox:setPosition(ccp(5, 150))
	self.m_editBox:setAnchorPoint(cc.p(0,0.5))
	self.m_editBox:setFontSize(20)
	self.m_editBox:setFontColor(cc.c3b(0,0,0))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_editBox:setPlaceHolder("输入脚本id或event")
    self.m_editBox:setPlaceholderFontColor(cc.c3b(255,0,0))
    self:addChild( self.m_editBox )

    --延迟执行的时间，秒
    local timg = CCLoadSprite:call("createScale9Sprite", "Mail_frame01.png")  
	timg:setAnchorPoint(0.5, 0.5)

    self.m_timeBox = cc.EditBox:create( cc.size(350, 50), timg)  --输入框尺寸，背景图片
	self.m_timeBox:setPosition(ccp(5, 100))
	self.m_timeBox:setAnchorPoint(cc.p(0,0.5))
	self.m_timeBox:setFontSize(15)
	self.m_timeBox:setFontColor(cc.c3b(0,0,0))
	self.m_timeBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_timeBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.m_timeBox:setPlaceHolder("延迟执行时间,默认为0")
    self.m_timeBox:setPlaceholderFontColor(cc.c3b(255,0,0))
    self:addChild( self.m_timeBox )

    --x轴坐标，内城定位使用
    local ximg = CCLoadSprite:call("createScale9Sprite", "Mail_frame01.png")  
	ximg:setAnchorPoint(0.5, 0.5)
	
    self.m_xBox = cc.EditBox:create( cc.size(100, 50), ximg)  --输入框尺寸，背景图片
	self.m_xBox:setPosition(ccp(5, 50))
	self.m_xBox:setAnchorPoint(cc.p(0,0.5))
	self.m_xBox:setFontSize(20)
	self.m_xBox:setFontColor(cc.c3b(0,0,0))
	self.m_xBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_xBox:setPlaceHolder("x轴")
    self.m_xBox:setPlaceholderFontColor(cc.c3b(255,0,0))
    self:addChild( self.m_xBox )

    --y轴坐标，内城定位使用
    local yimg = CCLoadSprite:call("createScale9Sprite", "Mail_frame01.png")  
	yimg:setAnchorPoint(0.5, 0.5)
	
    self.m_yBox = cc.EditBox:create( cc.size(100, 50), yimg)  --输入框尺寸，背景图片
	self.m_yBox:setPosition(ccp(110, 50))
	self.m_yBox:setAnchorPoint(cc.p(0,0.5))
	self.m_yBox:setFontSize(20)
	self.m_yBox:setFontColor(cc.c3b(0,0,0))
	self.m_yBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_yBox:setPlaceHolder("y轴")
    self.m_yBox:setPlaceholderFontColor(cc.c3b(255,0,0))
    self:addChild( self.m_yBox )

    --步进值，用于内城 上下左右微调
    local stepimg = CCLoadSprite:call("createScale9Sprite", "Mail_frame01.png")  
	stepimg:setAnchorPoint(0.5, 0.5)
	
    self.m_stepBox = cc.EditBox:create( cc.size(100, 50), stepimg)  --输入框尺寸，背景图片
	self.m_stepBox:setPosition(ccp(215, 50))
	self.m_stepBox:setAnchorPoint(cc.p(0,0.5))
	self.m_stepBox:setFontSize(20)
	self.m_stepBox:setFontColor(cc.c3b(0,0,0))
	self.m_stepBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
	self.m_stepBox:setPlaceHolder("步进")
    self.m_stepBox:setPlaceholderFontColor(cc.c3b(255,0,0))
    self:addChild( self.m_stepBox )

    --debug UI 文本
    self.ui.m_debugBox:setVisible(false)
    self.ui.m_debugList:setVisible(false)
    self.ui.m_debugBg:setVisible(false)

    return true
end

--[[********************************************************************************************
 * onCloseClick -- 关闭界面                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onCloseClick()
    self:call("closeSelf")
end

--[[********************************************************************************************
 * onPlayClick -- 执行测试脚本                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onPlayClick()
    local event = self.m_editBox:getText()
    local delay = tonumber( self.m_timeBox:getText() ) or 0
    local function runScript()
        LuaScriptGuideController:getInstance():push(event)
    end

    self:call("closeSelf")
    local scene = cc.Director:sharedDirector():getRunningScene()
    scene:runAction(utils.getDelayAction(delay, runScript))
end

--[[********************************************************************************************
 * onUIClick -- 查看ui命名                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onUIClick()
    if self.ui.m_debugBg:isVisible() then 
        self.ui.m_debugBox:setVisible(false)
        self.ui.m_debugList:setVisible(false)
        self.ui.m_debugBg:setVisible(false)
    else
        ScriptGuideController:call("share"):call("getAllUINames")
    end
end

--[[********************************************************************************************
 * setSceneTag -- 设置内城标记                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:setSceneTag()
    local scene = ImperialScene:call("getInstance")
    if scene then
        scene:call("onMoveToPos", self.sx, self.sy, 2, 0, 2, true)
        if self.tagImg == nil then 
            CCLoadSprite:call("doResourceByCommonIndex", 209, true)
            self.tagImg = CCLoadSprite:createSprite("new_crown_down.png")
            local layer = ImperialScene:call("getInstance"):getChildByName("m_touchLayer"):getChildByName("m_mainCityCarNode")

            self.tagImg:setAnchorPoint(0.5, 0)
            self.tagImg:setScale(10)
            layer:addChild( self.tagImg )
        end
        self.tagImg:setPosition( ccp(self.sx, self.sy) )
    end
end

--[[********************************************************************************************
 * onGotoClick -- 内城跳转并添加标记                                                              *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onGotoClick()
    self.sx = tonumber( self.m_xBox:getText() ) or 0
    self.sy = tonumber( self.m_yBox:getText() ) or 0
    self:setSceneTag()
end

--[[********************************************************************************************
 * onUpClick -- 上移动                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onUpClick()
    self.sx = tonumber( self.m_xBox:getText() ) or 0
    self.sy = tonumber( self.m_yBox:getText() ) or 0
    local step = tonumber( self.m_stepBox:getText() ) or 0
    self.sy = self.sy + step
    self.m_xBox:setText(self.sx)
    self.m_yBox:setText(self.sy)
    self:setSceneTag()
end

--[[********************************************************************************************
 * onDownClick -- 下移动                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onDownClick()
    self.sx = tonumber( self.m_xBox:getText() ) or 0
    self.sy = tonumber( self.m_yBox:getText() ) or 0
    local step = tonumber( self.m_stepBox:getText() ) or 0
    self.sy = self.sy - step
    self.m_xBox:setText(self.sx)
    self.m_yBox:setText(self.sy)
    self:setSceneTag()
end

--[[********************************************************************************************
 * onLeftClick -- 左移动                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onLeftClick()
    self.sx = tonumber( self.m_xBox:getText() ) or 0
    self.sy = tonumber( self.m_yBox:getText() ) or 0
    local step = tonumber( self.m_stepBox:getText() ) or 0
    self.sx = self.sx - step
    self.m_xBox:setText(self.sx)
    self.m_yBox:setText(self.sy)
    self:setSceneTag()
end

--[[********************************************************************************************
 * onRightClick -- 右移动                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onRightClick()
    self.sx = tonumber( self.m_xBox:getText() ) or 0
    self.sy = tonumber( self.m_yBox:getText() ) or 0
    local step = tonumber( self.m_stepBox:getText() ) or 0
    self.sx = self.sx + step
    self.m_xBox:setText(self.sx)
    self.m_yBox:setText(self.sy)
    self:setSceneTag()
end

--[[********************************************************************************************
 * showAllUINamesDebugText -- 显示ui名称文本设置                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:showAllUINamesDebugText()
    -- self.ui.m_debugBox:setString( names )
    self.ui.m_debugBox:setVisible(true)
    self.ui.m_debugList:setVisible(true)
    self.ui.m_debugBg:setVisible(true)
    local names = {}
    local data = LuaScriptGuideController:getInstance().debugUINames
    for key, _ in pairs(data) do
        local d = {}
        d.show = key
        d.copy = key
        table.insert(names, d)
    end
    self.ui:setTableViewDataSource("m_debugList", names)
end

function ScriptGuideGMView:onDataClick()
    if self.ui.m_debugBg:isVisible() then 
        self.ui.m_debugBox:setVisible(false)
        self.ui.m_debugList:setVisible(false)
        self.ui.m_debugBg:setVisible(false)
        return
    end
    -- self.ui.m_debugBox:setString( datas )
    self.ui.m_debugBox:setVisible(true)
    self.ui.m_debugList:setVisible(true)
    self.ui.m_debugBg:setVisible(true)

    local datas = {}
    local d1 = {}
    d1.show = "本地数据"
    d1.copy = "本地数据"
    table.insert(datas, d1)
    local data = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    for key, v in pairs(data.localDataPool) do
        local d = {}
        d.show = key .."   " .. v
        d.copy = key
        table.insert(datas, d)
    end
    local d2 = {}
    d2.show = "服务器数据"
    d2.copy = "服务器数据"
    table.insert(datas, d2)
    for key, v in pairs(data.serverDataPool) do
        local d = {}
        d.show = key .."   " .. v
        d.copy = key
        table.insert(datas, d)
    end
    local d3 = {}
    d3.show = "动态数据"
    d3.copy = "动态数据"
    table.insert(datas, d3)
    for key, _ in pairs(data.dynamicDataHood) do
        local d = {}
        d.show = key .."   " .. LuaScriptGuideController:getInstance().sys.dataPoolMgr.dyDesPool[key] .. "   " .. LuaScriptGuideController:getInstance().sys.dataPoolMgr:getDynamicData(key)
        d.copy = key
        table.insert(datas, d)
    end
    self.ui:setTableViewDataSource("m_debugList", datas)
end

--[[********************************************************************************************
 * onEnter                                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onEnter()
    registerScriptObserver(self, self.showAllUINamesDebugText, "showAllUINamesDebug")
end

--[[********************************************************************************************
 * onExit                                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideGMView:onExit()
    unregisterScriptObserver(self, "showAllUINamesDebug")
    if self.tagImg then 
        self.tagImg:removeFromParent()
    end
end

return ScriptGuideGMView