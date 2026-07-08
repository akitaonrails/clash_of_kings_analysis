require("game.setting.PermitCommandController")

local PermitCommandView = class("PermitCommandView", function()
    return cc.Layer:create()
end
)
PermitCommandView.__index = PermitCommandView

local PermitCommandButtonTag = {
    Null = 0,       
    Accept = 1,       -- 同意
    Reject = 2,      -- 不同意
    Close = 3,      -- 关闭
    Jump = 4,      -- 跳转
    GoBack = 5,      -- 重新查看
    Cancel = 6,      -- 确认取消
}

local PermitCommandTypeTag = {
    Null = 0,       
    Statement = 1,       -- 同意、不同意、重新查看、取消
    Read = 2,      -- ”X"
    Jump = 3,      -- ”X" + 跳转
}

--跳转类型
local JumpType = 
{
    JumpActivity = 1001, -- 活动
    JumpBuilding = 1002, -- 建筑
    JumpDailyAct = 1003, --每日任务界面
    JumpEquipLongjing = 1004, --龙晶充能界面
    JumpLiBao = 1005, --礼包
    JumpBanding = 1006, --账号绑定
}

------------------------------------------ PermitCommandView Start --------------------------------------------
function PermitCommandView:create(tbl)
    dump("PermitCommandView:create")
	local view = PermitCommandView.new()
    Drequire("game.setting.PermitCommandView_ui"):create(view, 0)
	if view:initView(tbl) == false then
		return nil
	end
  	return view
end

function PermitCommandView:initView(tbl)
    self.m_info = tbl
    self.m_nowIndex = 1
    if self.m_info[self.m_nowIndex] == nil then
        return false
    end
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)

    local colorLayer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    self:addChild(layer,-999)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("103774"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_noButton, getLang("115045"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_jumpButton, getLang("108525"))

    dump(self.m_info, "cjy self.m_infoself.m_infoself.m_infoself.m_infoself.m_info")
    return self:setData()
end

function PermitCommandView:setData(  )
         -- "code"          = "tiaozhuanma_test6"
         -- "content"       = "英文内容_test6英文内容_test6英文内容_test6英文内容_test6英文内容_test6英文内容_test6英文内容_test6英文内容_test6英文内容_test6。 英文内容_test6"
         -- "picname"       = "shengmingid_test6.png"
         -- "statementid"   = "shengmingid_test999"
         -- "statementtype" = "2"
         -- "time"          = "1534226400000,1534434900000"
         -- "title"         = "英文标题_test6"

    if self.m_info[self.m_nowIndex] == nil then
        return false
    end

    self.ui.m_titleLabel:setString(self.m_info[self.m_nowIndex].title)

    --pic
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    if self.m_info[self.m_nowIndex].picname then
        -- 1期功能，图片名写死
        -- local iconName = self.m_info[self.m_nowIndex].picname
        -- local iconSpr = CCLoadSprite:createSprite(iconName)
        -- if not iconSpr then
        local iconSpr = CCLoadSprite:createSprite("permitCommandDefault.png")
        -- end
        if iconSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, 420, true)
            iconSpr:setAnchorPoint(cc.p(0.5,0.5))
            self.ui.node_pic:addChild(iconSpr)
        end
    end

    -- content
    local tempText = self.m_info[self.m_nowIndex].content
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)
    local function formatText(text)
        return string.gsub(text,"\\n","\n")
    end
    tempText = formatText(tempText)
    dump(tempText,"hxq tempText is")
    local contentLabel = IFHyperlinkText:call("create","<s 20><c ffeadbff>"..tempText,cc.size(viewSize.width,0), false, false)
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)

    local msgHeight = contentLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));

    --type reset
    if tonumber(self.m_info[self.m_nowIndex].statementtype) == PermitCommandTypeTag.Statement then
        self.ui.m_closeButton:setVisible(false)
        self.ui.m_jumpButton:setVisible(false)
        self.ui.m_okButton:setVisible(true)
        self.ui.m_noButton:setVisible(true)
    elseif tonumber(self.m_info[self.m_nowIndex].statementtype) == PermitCommandTypeTag.Read then
        self.ui.m_closeButton:setVisible(true)
        self.ui.m_jumpButton:setVisible(false)
        self.ui.m_okButton:setVisible(false)
        self.ui.m_noButton:setVisible(false)
    elseif tonumber(self.m_info[self.m_nowIndex].statementtype) == PermitCommandTypeTag.Jump then
        self.ui.m_closeButton:setVisible(true)
        self.ui.m_jumpButton:setVisible(true)
        self.ui.m_okButton:setVisible(false)
        self.ui.m_noButton:setVisible(false)
    end

    return true
end

function PermitCommandView:commonCB(  )
    self.m_nowButtonIndex = PermitCommandButtonTag.Cancel
    --打点
    self:sendCommand()
end

function PermitCommandView:onEnter()
    dump("PermitCommandView:onEnter")
    registerScriptObserver(self, self.commonCB, "Permit_select_back")
end

function PermitCommandView:onExit()
    dump("PermitCommandView:onExit")
    unregisterScriptObserver(self, "Permit_select_back")
end

function PermitCommandView:onTouchBegan(x, y)
    return true
end

function PermitCommandView:onTouchMoved(x, y)
end

function PermitCommandView:onTouchEnded(x, y)
end

function PermitCommandView:onCloseButtonClick(  )
    self:checkButtonState(PermitCommandButtonTag.Close)
end

function PermitCommandView:onOkButtonClick(  )
    self:checkButtonState(PermitCommandButtonTag.Accept)
end

function PermitCommandView:onNoButtonClick(  )
    self:checkButtonState(PermitCommandButtonTag.Reject)
end


function PermitCommandView:onJumpButtonClick(  )
    self:checkButtonState(PermitCommandButtonTag.Jump)
end

function PermitCommandView:checkButtonState( selectedBtnIndex )
    self.m_nowButtonIndex = selectedBtnIndex
    --打点
    
    if selectedBtnIndex == PermitCommandButtonTag.Reject then -- 拒绝
        Drequire("game.setting.PermitCommandYesNoDialog"):create(self.m_info[self.m_nowIndex].statementid, PermitCommandButtonTag.GoBack)
    elseif selectedBtnIndex == PermitCommandButtonTag.Jump then -- 跳转        
        --处理跳转
        self:solveJumpView(self.m_info[self.m_nowIndex].code)
        self:checkCloseSelf()
    else
        self:sendCommand()
    end
end

function PermitCommandView:sendCommand( )
    --回传
    PermitCommandController:sendCB(self.m_info[self.m_nowIndex].statementid, self.m_info[self.m_nowIndex].time, self.m_nowButtonIndex)
    self:checkCloseSelf()
end

function PermitCommandView:checkCloseSelf()
    --判断是否继续弹出
    self.m_nowIndex = self.m_nowIndex + 1
    if self.m_nowButtonIndex == PermitCommandButtonTag.Jump or (self.m_nowIndex > #self.m_info) then
        --停止弹出
        self:removeFromParent()
    else
        if self:setData() == false then
            self:removeFromParent()
        end
    end
end

function PermitCommandView:solveJumpView(code)
    -- 跳转
    local jumpTbl = string.split(code,";")
    if not jumpTbl or not jumpTbl[1] or code == "" then
        dump("PermitCommandView:solveJumpView has no code!!!")
        return
    end
    _jumpType = tonumber(jumpTbl[1])
    PopupViewController:call("removeAllPopupView")
    if _jumpType == JumpType.JumpActivity then
        local obj = ActivityController:call("getInstance"):call("getActObj", tostring(jumpTbl[2]))
        if obj then
            -- 数据
            local activityData = ActivityController:call("getInstance"):call("getSortedActivityIds")
            activityData = arrayToLuaTable(activityData)
            -- 获取活动的详细信息 请求后台
            ActivityController:call("getInstance"):call("getActivityDetailInfo")
            if (not activityData) then
                LuaController:flyHint("", "", getLang("168108"))
                return
            end
            
            ActivityController.getInstance():shouActUIById(tostring(jumpTbl[2]))
        else
            LuaController:flyHint("", "", getLang("168108"))
        end
    elseif _jumpType == JumpType.JumpBuilding then
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId ~= SCENE_ID_MAIN then
            local world = WorldMapView:call("instance")
            if world then
                world:call("leaveWorld")
            else 
                SceneController:call("gotoScene", SCENE_ID_MAIN)
            end
        else
            
            CCCommonUtilsForLua.jumpToTarget(1, tonumber(jumpTbl[2]))
        end
    elseif _jumpType == JumpType.JumpDailyAct then        
        CCCommonUtilsForLua.jumpToTarget( 7, "13" )

    elseif _jumpType == JumpType.JumpEquipLongjing then
        local uuid = EquipmentController:call("FindOnEquipBySite", 6)
        local colorPage = 1
        
        if (uuid ~= "") then
            local info = EquipmentController:call("getMyEquipInfoByUuid", uuid)
            if (info) then
                colorPage = info:call("getColor")
            end            
            local view1 = Drequire("game.longjing.EquipLongjingView"):create(colorPage)         
            PopupViewController:addPopupInView(view1)
            if CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") then
                --龙晶充能
                local view = Drequire("game.longjing.LongjingInfoView"):create(uuid)
                PopupViewController:addPopupView(view)
            end
        else
            --龙晶界面
            local view = Drequire("game.longjing.EquipLongjingView"):create(colorPage)          
            PopupViewController:addPopupInView(view)
        end               

    elseif _jumpType == JumpType.JumpLiBao then
        

        local libaoIds = string.split(jumpTbl[2],",")
        if jumpTbl[2] == "" then
            --默认跳转到礼包购买界面           
            LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
        else
            --礼包参数界面
            LiBaoController.getInstance():getLiBaoViewByIds(libaoIds)
        end
    elseif _jumpType == JumpType.JumpBanding then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("OpenSetAccountView"), "name")
        LuaController:call("openPopViewInLua", dict)
    end
end

return PermitCommandView
--[[
    local tbl = {{
        code = "1004;",
        content = "你好 我们送你个大礼包\n快来领取吧\n列王纷争工作室 谢谢",
        picname = "ui_steel",
        statementid = "114",
        statementtype = "3",
        time = "1540891200000;1540943700000",
        title = "感恩回馈"
    }}
    Drequire("game.setting.PermitCommandView"):create(tbl)--]]
