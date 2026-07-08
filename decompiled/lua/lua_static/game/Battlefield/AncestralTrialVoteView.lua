--[[
	先祖战场视频流畅度投票界面
	2018.11.5	Awen
]]

local AncestralTrialVoteView = class("AncestralTrialVoteView", function()
    return PopupBaseView:create()
end)
AncestralTrialVoteView.__index = AncestralTrialVoteView

function AncestralTrialVoteView.create()
	local view = AncestralTrialVoteView.new()
	Drequire("game.Battlefield.AncestralTrialVoteView_ui"):create(view, 1)
    -- Drequire("game.QuestionActivity.QuestionAnswerView_ui"):create(view,1)

	if view:initView() == false then
		return nil
	end
  	return view
end

function AncestralTrialVoteView:initView()
    Dprint("AncestralTrialVoteView:initView")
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

    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    if isPad then
    	self.ui.m_belowNode:setScale(0.8)
    end

    local _dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local _json = _dpath .. "ui_dati.json"
    local _atlas = _dpath .. "sk_dati_face.atlas"
    
    if cc.FileUtils:getInstance():isFileExist(_json) and cc.FileUtils:getInstance():isFileExist(_atlas) then 
        local _anim = IFSkeletonAnimation:call("create", _json, _atlas)
        if _anim then 
            _anim:setPosition(0,-30) 
            self.ui.m_picNode:addChild(_anim)
            _anim:setAnimation(0, "daiji", true)
        end
    end

    self.ui.m_labelTitle:setString(getLang("137804"))   --137804=投票
    self.ui.m_labelDes:setString(getLang(BattlefieldController.getInstance().v_ancestralVote.desc))

    local _options = BattlefieldController.getInstance().v_ancestralVote.options or {}
    for i=1,4 do
        if i <= #_options then
            self.ui['m_nodeOption'..i]:setVisible(true)
            self.ui['m_labelOptionItem'..i]:setString(tostring(i))
            self.ui['m_labelOptionText'..i]:setString(getLang(_options[i]))
        else
            self.ui['m_nodeOption'..i]:setVisible(false)
        end
        self.ui['m_sprSel'..i]:setVisible(false)
    end
    self.v_curSel = -1
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSubmit, getLang('114047'))		--114047=提交
        
    return true
end

-- 点击关闭
function AncestralTrialVoteView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

-- 点击选项
function AncestralTrialVoteView:onClickBtnOption( btn )
    if btn and self.v_curSel ~= btn:getTag() then
        self.v_curSel = btn:getTag()
        Dprint("AncestralTrialVoteView:onClickBtnOption", self.v_curSel)
        self.ui.m_btnSubmit:setEnabled(true)
        for i=1,4 do
            self.ui['m_sprSel'..i]:setVisible(i == self.v_curSel)
        end
    end
end

-- 点击提交
function AncestralTrialVoteView:onClickBtnSubmit(  )
    Dprint("AncestralTrialVoteView:onClickBtnSubmit", self.v_curSel)
    if self.v_curSel > 0 then
        self.ui.m_btnSubmit:setEnabled(false)
        BattlefieldController.getInstance():reqAncestralVote(self.v_curSel)

        -- test code
        -- BattlefieldController.getInstance():ackAncestralVote({result=1})
    end
end

function AncestralTrialVoteView:onEnter()
	registerScriptObserver(self, self.onClickBtnClose, 'AncestralTrialVoteView:onClickBtnClose')
end

function AncestralTrialVoteView:onExit(  )
	unregisterScriptObserver(self, 'AncestralTrialVoteView:onClickBtnClose')
end

function AncestralTrialVoteView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialVoteView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtnClose()
	end
end

return AncestralTrialVoteView