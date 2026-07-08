local VoidBattlefieldVSView = class("VoidBattlefieldVSView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldVSView.__index = VoidBattlefieldVSView

function VoidBattlefieldVSView:create(params)
    local view = VoidBattlefieldVSView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldVSView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldVSView:initView(params)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    self.hasShow = false
	self:setView(params)
	
    return true
end

function VoidBattlefieldVSView:onTouchBegan(x, y)
	return true
end

function VoidBattlefieldVSView:onTouchMoved(x, y)

end

function VoidBattlefieldVSView:onTouchEnded(x, y)
    PopupViewController:call("removePopupView", self)
    -- 弹出战斗结果
    YesNoDialog:call("show", self.resultTxt)
end

function VoidBattlefieldVSView:setView(params)
    dump("VoidBattlefieldVSView", params)
    if params == nil then
        return
    end

    -- winnerUid|string|胜者uid
    -- atkUid|string|攻击者uid
    -- atkName|string|攻击者姓名
    -- atkPic|string|头像信息
    -- atkPicVer|int|头像信息
    -- attScore|int|攻击者得分
    -- defUid|string|防守者uid
    -- defName|string|防守者姓名
    -- defPic|string|头像信息
    -- defPicVer|int|头像信息
    -- defScore|int|防守者得分

    local head1 = CCCommonUtilsForLua:call("makeUserHeadIcon",params.atkUid, "g007_middle", params.atkPicVer, 0, 185)
    local head2 = CCCommonUtilsForLua:call("makeUserHeadIcon",params.defUid, "g008_middle", params.defPicVer, 0, 185)
    self.ui.m_nodeHead1:addChild(head1)
    self.ui.m_nodeHead2:addChild(head2)
    self.ui.m_lblPlayerName1:setString(params.atkName)
    self.ui.m_lblPlayerName2:setString(params.defName)

    self.resultTxt = ""
    if params.winnerUid == params.atkUid then 
        self.resultTxt = _lang_3("4514017", params.atkName, params.defName, params.attScore)
    else 
        self.resultTxt = _lang_3("4514018", params.atkName, params.defName, params.attScore)
    end

    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:runOpenAction(dt) end, 0.5, false)
end

function VoidBattlefieldVSView:runOpenAction(dt)
    if self.hasShow == true then 
        return
    end
    self.hasShow = true
    local mv1 = cc.MoveTo:create(0.3,ccp(-210,-120))
    local mv2 = cc.MoveTo:create(0.3,ccp(210,120))
    local delay1 = cc.DelayTime:create(1.0)
    local delay2 = cc.DelayTime:create(4.0)

    local callfunAni = cc.CallFunc:create(function()
        CCCommonUtilsForLua:call("createFictitiousMarchArmy")
        self:setVisible(false)
    end)

    local callfunEnd = cc.CallFunc:create(function()
        PopupViewController:call("removePopupView", self)
        -- 弹出战斗结果
        YesNoDialog:call("show", self.resultTxt)
    end)

    local seq2 = cc.Sequence:create(mv2,delay1,callfunAni,delay2,callfunEnd)
    self.ui.m_layerPlayer1:runAction(mv1)
    self.ui.m_layerPlayer2:runAction(seq2)
	
end

function VoidBattlefieldVSView:onEnter()
	
end

function VoidBattlefieldVSView:onExit()
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

return VoidBattlefieldVSView