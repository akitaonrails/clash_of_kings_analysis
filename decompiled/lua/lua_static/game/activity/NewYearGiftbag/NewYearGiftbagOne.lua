-- @Author: cjh
-- @Desc:   策划送礼
-- @Note:   None

local NewYearGiftbagOne = class("NewYearGiftbagOne", function( )
    return PopupBaseView:create()
 end)


function NewYearGiftbagOne:ctor()

end

function NewYearGiftbagOne:create()

    local view = NewYearGiftbagOne.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewYearGiftbagOne.ccbi",1,viewSize,true,{'onClickGo1','onClickGo2'})
    if view:initView() then 
        return view
    end 
end 
function NewYearGiftbagOne:onEnter()
    if self.checkUseNewCfg then
        self.ui.m_skyNode:setVisible(true)
        self.ui.m_subNode1:setVisible(false)
    end
end

function NewYearGiftbagOne:onExit()
end

function NewYearGiftbagOne:initView()
    local open = CCCommonUtilsForLua:isFunOpenByKey("planner_bless") 
    self.m_ctrl = require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance()
    gNotifierCenter:listen(self.m_ctrl.plannerbless_step, self.refreshStep, self)
    self.checkUseNewCfg = true
    local ret = self.m_ctrl:checkUseNewCfg()
    if ret and tonumber(ret) == 1 then
        self.checkUseNewCfg = true
    end
    -- gNotifierCenter:listen(self.m_ctrl.plannerbless_data, self.refreshData, self)
    -- if self.m_ctrl:getPresentData() then
    --     self.m_ctrl:reqPresentData()
    -- end
    self.ui.m_upBg1:setVisible(false)
    self.ui.m_downBg1:setVisible(false)
    self.ui.m_chooseDes1:setColor(cc.c3b(135,83,40))
    self.ui.m_chooseDes2:setColor(cc.c3b(135,83,40))
    self.ui.m_upBg1:setScaleY(0.8)
    self.ui.m_upBg2:setScaleY(0.8)
    self.ui.m_downBg1:setScaleY(0.8)
    self.ui.m_downBg2:setScaleY(0.8)
    self.ui.m_chooseNode1:setPositionY(-26)
    self:refreshData()

    -- utils.requestServer("worshipGodOfWealth.data", nil, nil, function ( tbl )
    --     local tbl = dictToLuaTable(tbl)
    --     print("aa")
    -- end )
    
    -- self.ui.m_btnCall:setEnabled(false)
    -- print("aa")
    -- local info = ToolController:call("getToolInfoByIdForLua",tonumber(213918))
    -- self.ui.m_tipTxt:setString(info:call("getName").."\n".._lang(info.des))
    -- self.ui.m_nameText:setString("运营策划")
    -- self.ui.m_contentTxt:setString("尊敬的领主大人\n\n祝您新春大吉，每天游戏不卡顿。\n\n接下来我们将进行200分钟的临时维护，请您做好下线准备。")
    self.ui.m_needTip:setString(getLang(370013))
    self:updateTalker()
    self:initTouchLayer()
    self:initEnterAction()
    self:initDescUI()
    return true 

end

function NewYearGiftbagOne:initDescUI()
    local contentLabel = cc.Label:create()
    contentLabel:setAnchorPoint(cc.p(0, 0))
    contentLabel:setSystemFontSize(18)
    contentLabel:setColor(cc.c3b(63, 42, 30))
    contentLabel:setString(getLang(self.m_ctrl.group_para3[2])) --‘永久’
    contentLabel:setPositionY(0)
    contentLabel:setDimensions(480, 0)
    contentLabel:setAnchorPoint(cc.p(0,0))

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(cc.size(480, 75))
    scrollView:setPosition(cc.p(0, 0))
    scrollView:setAnchorPoint(cc.p(0.5, 0.5))
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:addChild(contentLabel)
    scrollView:setPosition(cc.p(-230, 26))
    self.ui.m_desNode:addChild(scrollView)
    scrollView:setContentOffset(cc.p(0, 75 - contentLabel:getContentSize().height))

    scrollView:addChild(contentLabel)
end

function NewYearGiftbagOne:initEnterAction()
    self.ui.m_skyNode:setScale(0.1)
    local scaleTo = cc.ScaleTo:create(0.2,1)
    self.ui.m_skyNode:runAction(scaleTo)
end

function NewYearGiftbagOne:updateTalker()
    if self.checkUseNewCfg then
        local talker = self.m_ctrl:getCurDayTalker()

        if talker and not string.isNilOrEmpty(talker) then
            local sf = CCLoadSprite:call("getSF", talker..".png")
            if sf then
                self.ui.m_talker:setSpriteFrame(sf)
            end
        end
    end
end

function NewYearGiftbagOne:initTouchLayer()
    self.touchLayer = cc.Layer:create()
	self.ui.m_skyNode:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function NewYearGiftbagOne:onTouchBegan (x, y)
    if isTouchInside(self.ui.m_frameNode, x, y) then
        return true
    else
        self:call("closeSelf")
        return false
    end
    return false
end

function NewYearGiftbagOne:onTouchEnded (x, y)
    if isTouchInside(self.ui.m_frameNode, x, y) then
        if isTouchInside(self.ui.m_Choose1, x, y) then
            self:onClickGo1()
            self.ui.m_downBg1:setVisible(false)
            self.ui.m_downBg2:setVisible(true)
            self.ui.m_upBg1:setVisible(true)
            self.ui.m_upBg2:setVisible(false)
            self.ui.m_chooseDes1:setColor(cc.c3b(255, 255, 255))
            self.ui.m_chooseDes2:setColor(cc.c3b(135,83,40))
        elseif isTouchInside(self.ui.m_Choose2, x, y) then
            self.ui.m_downBg1:setVisible(true)
            self.ui.m_downBg2:setVisible(false)
            self.ui.m_upBg1:setVisible(false)
            self.ui.m_upBg2:setVisible(true)
            self.ui.m_chooseDes2:setColor(cc.c3b(255, 255, 255))
            self.ui.m_chooseDes1:setColor(cc.c3b(135,83,40))
            self:onClickGo2()
        end
    else
        self:call("closeSelf")
    end
end

function NewYearGiftbagOne:onClickGo1()
    print("onClickGo1")
    self.group_para2_key = self.m_ctrl.group_para2_buttons[1]
    if self.m_ctrl:getPresentStep() then
        self.m_ctrl:reqPresentStep("1", self.group_para2_key)
    end
end

function NewYearGiftbagOne:onClickGo2()
    print("onClickGo2")
    self.group_para2_key = self.m_ctrl.group_para2_buttons[2]
    if self.m_ctrl:getPresentStep() then
        self.m_ctrl:reqPresentStep("1", self.group_para2_key)
    end
end

function NewYearGiftbagOne:refreshData()
    
    for k,v in pairs(self.m_ctrl.group_para2_buttons) do        
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnGo" .. k], getLang(v))
    end
    
    self.ui.m_nameText:setString(getLang(self.m_ctrl.group_para3[1]))
    self.ui.m_contentTxt:setString(getLang(self.m_ctrl.group_para3[2]))

    if self.checkUseNewCfg then
        self.ui.m_title:setString(getLang(self.m_ctrl.group_para3[1]))
        self.ui.m_descTxt:setVisible(false)
        self.ui.m_descTxt:setString(getLang(self.m_ctrl.group_para3[2]))
        -- local pos = self.ui.m_descTxt:getPosition()
        -- local labelVal = cc.LabelTTF:create()
        -- labelVal:setAnchorPoint(cc.p(0, 0.5))
        -- labelVal:setPosition(pos)
        -- labelVal:setFontSize(18)

        -- labelVal:setString("Fountain Shards can be obtained via the in-game features and receiving from friends. Collect a whole set of Fountain Shards and you can draw Gold for once, which will provide a random big amount of Gold. Players from all servers share the prize pool of 120 million Gold. If there's no Gold in the prize pool, you won't be able to get Gold. Hurry up!")

        local size = self.ui.m_descTxt:getContentSize()
        if size.height >= 75 then
            self.ui.m_descTxt:setScaleY(0.7)
        else
            self.ui.m_descTxt:setScale(1)
        end
        for k,v in pairs(self.m_ctrl.group_para2_buttons) do  
            self.ui["m_chooseDes"..k]:setString(getLang(v))
        end
    end
end

function NewYearGiftbagOne:refreshStep()

    local NewYearGiftbagTwo = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagTwo")
    local view = NewYearGiftbagTwo:create(self.group_para2_key)
    if view then
        PopupViewController:addPopupView(view)
    end

    self:call("closeSelf")
end

function NewYearGiftbagOne:onCleanup()
	gNotifierCenter:ignoreScope(self)
end

return NewYearGiftbagOne
