--[[
	先祖战场说明界面
	2018.6.27	Awen
]]

local AncestralTrialHelpView = class("AncestralTrialHelpView", function()
    return PopupBaseView:create()
end)
AncestralTrialHelpView.__index = AncestralTrialHelpView

POS_ANCESTRAL_HELP = "1"    --杀戮战场主界面右边叹号帮助文本
POS_ANCESTRAL_SCORE = "2"   --杀戮战场战斗中左边积分的表格
POS_TEAM_HELP = "3"         --文明争霸主界面右边叹号帮助文本
POS_ANCESTRAL_VIDEO = "4"   --视频界面下面的文字

----------------------------------------- AncestralTrialHelpTableTitle [Start] ----------------------------------------- 
-- 帮助中的表格表头
local AncestralTrialHelpTableTitle = class("AncestralTrialHelpTableTitle",
    function()
        return cc.Layer:create() 
    end
)

function AncestralTrialHelpTableTitle.create()
    local ret = AncestralTrialHelpTableTitle.new()
    ret:initView()
    return ret
end

function AncestralTrialHelpTableTitle:initView(  )
    Dprint('AncestralTrialHelpTableTitle:initView')
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/BattlefieldAncestralHelpCell1.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("loadccb AncestralTrialHelpTableTitle error -->"..ccbiURL)
        return
    end
    self:addChild(nodeccb)
    
    self.m_numLabel:setString(getLang('3200030')) --3200030=积分
    self.m_reLabel:setString(getLang('3200031'))  --3200031=奖励
end
----------------------------------------- AncestralTrialHelpTableTitle [end] ---------------------------------------- 
----------------------------------------- AncestralTrialHelpTableCell [Start] ----------------------------------------- 
-- 帮助中的表格项
local AncestralTrialHelpTableCell = class("AncestralTrialHelpTableCell",
    function()
        return cc.Layer:create() 
    end
)

function AncestralTrialHelpTableCell.create(data)
	local ret = AncestralTrialHelpTableCell.new()
    ret:initView(data)
    return ret
end

function AncestralTrialHelpTableCell:initView( data )
	local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/BattlefieldAncestralHelpCell2.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("loadccb AncestralTrialHelpTableCell error -->"..ccbiURL)
        return
    end
    self:addChild(nodeccb)

    -- 是否已获得
    self.m_sprYes:setVisible(data.scoreMode and data.isGain)

    local _colorTable = {0, 0, 0}
    if data.scoreMode and (not data.isGain) then
        _colorTable = {147, 147, 147}
    else
        local _colorList = string.split(data.color, ';')
        for i,v in ipairs(_colorList or {}) do
            _colorTable[i] = tonumber(v) or 0                
        end    
    end
    -- 数量
    self.m_numLabel1:setString(CC_CMDITOA(data.Bonus_points))
    self.m_numLabel1:setColor(cc.c3b(_colorTable[1],_colorTable[2],_colorTable[3]))
    -- 描述
    self.m_desLabel1:setString(BattlefieldController.getInstance().getAncestralScoreDesc(data))

    self.m_desLabel1:setColor(cc.c3b(_colorTable[1],_colorTable[2],_colorTable[3]))
    -- 图标
    local _icon = CCLoadSprite:createSprite(data.icon..'.png')
    if _icon then
        CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 45, false)
        CCCommonUtilsForLua:call("setSpriteGray", _icon, data.scoreMode and (not data.isGain))
        self.m_iconNode:addChild(_icon)
    end

    -- 动态适配高度
    local _rootHeight = self.m_root:getContentSize().height
    local _desHeight = self.m_desLabel1:getContentSize().height
    if _desHeight > _rootHeight then
        self.m_root:setContentSize(self.m_root:getContentSize().width, _desHeight + 10)
        local _offset = (_desHeight - _rootHeight) / 2
        local _desY = self.m_nodeContent:getPositionY()
        self.m_nodeContent:setPositionY(_desY + _offset + 5)
    end
end
----------------------------------------- AncestralTrialHelpTableCell [end] ---------------------------------------- 
function AncestralTrialHelpView.create(battleType, pos)
	local view = AncestralTrialHelpView.new()
	Drequire("game.Battlefield.AncestralTrialHelpView_ui"):create(view, 0)

	if view:initView(battleType, pos) == false then
		return nil
	end
  	return view
end

function AncestralTrialHelpView:initView(battleType, pos)
    self.v_pos = pos
	Dprint("AncestralTrialHelpView:initView",battleType,pos)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    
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

	-- 标题
	self.ui.m_titleLabel:setString(getLang('3200011'))   --3200011=战斗说明

    -- 读取数据
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_des")
    -- dump(_xmlData, 'AncestralTrialHelpView:initView _xmlData  '..battleType)
    if not _xmlData then
        -- print('AncestralTrialHelpView:initView [war_trial_des is nil]')
        return false
    end

    local _infoData = {}
    for k,v in pairs(_xmlData) do
        if tonumber(v.battlefield) == battleType and v.pos == pos then
            table.insert(_infoData, v)
        end
    end

    table.sort(_infoData, function ( a,b )
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)
    -- dump(_infoData, 'AncestralTrialHelpView:initView _infoData  '..battleType)
    if table_is_empty(_infoData) then
        -- print('AncestralTrialHelpView:initView [_infoData is empty]')
        return false
    end

	-- 创建表格
	self.ui.m_listNode:removeAllChildren()
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_listNode:getContentSize()
    if pos == POS_ANCESTRAL_VIDEO then
        _viewSize = cc.size(_viewSize.width, _viewSize.height - self.ui.m_nodeVideo:getContentSize().height + self.ui.m_sprLine:getPositionY())
    end
    _scrollView:setViewSize(_viewSize)
    _scrollView:setPosition(CCPoint(0,0))
    _scrollView:setScale(1.0)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setDirection(1)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(_scrollView)

    local _height = 0
    local _offsetX = 5  --x偏移
    local _txtWidth = _viewSize.width - _offsetX - _offsetX
    local _mainNode = cc.Node:create()

    for i,v in ipairs(_infoData) do
        if v.type == '0' then --文本
            local _txtWord = ''
            if v.des == '3200021' then
                --3200021=1.战斗开始，每个玩家都会获得系统发放的{0}级步兵，骑兵，弓兵，车兵各{1}名
                _txtWord = getLang(v.des, BattlefieldController.getInstance().v_ancestralSetting['k1'], BattlefieldController.getInstance().v_ancestralSetting['k2'])
            elseif v.des == '3200022' then
                --3200022=2.战斗开始，每个玩家都会获得{0}，获得的道具只能在先祖战场中使用
                local _itemText = ''
                local _itemList = string.split(BattlefieldController.getInstance().v_ancestralSetting['k3'],'|')
                for i,v in ipairs(_itemList) do
                    local _item = string.split(v, ';')
                    if #_item >= 2 then
                        _itemText = _itemText..' '..getLang(CCCommonUtilsForLua:getPropById(_item[1], "name"))..'x'.._item[2]
                    end
                end
                _txtWord = getLang(v.des, _itemText)
            elseif v.des == '3200025' then
                --3200025=战斗开始后，以{0}为间隔，会不断缩小安全区。除了安全区以外的区域，均会被火覆盖。
                _txtWord = getLang(v.des, BattlefieldController.getInstance().v_ancestralSetting['k4'])
            else
                _txtWord = getLang(v.des)
            end 
            local _fontSize = tonumber(v.size) or 20
            local _txt = cc.Label:createWithSystemFont(_txtWord, "Helvetica", _fontSize, cc.size(0.0,0))
            local _colorTable = {0, 0, 0}
            local _colorList = string.split(v.color, ';')
            for i,v in ipairs(_colorList or {}) do
                _colorTable[i] = tonumber(v) or 0                
            end
            _txt:setColor(cc.c3b(_colorTable[1],_colorTable[2],_colorTable[3]))
            _txt:setDimensions(_txtWidth, 0)
            _txt:setAnchorPoint(cc.p(0, 0))
            _mainNode:addChild(_txt)
            _height = _height + _txt:getContentSize().height
            _txt:setPosition(cc.p(_offsetX, -_height))
        elseif v.type == '1' then   --表格
            -- 整理表格数据
            local _xmlData2 = CCCommonUtilsForLua:getGroupByKey(v.des)
            local _tableData = {}
            for k,v in pairs(_xmlData2) do
                table.insert(_tableData, v)
            end
            table.sort(_tableData, function ( a,b )
                return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
            end)
            -- dump(_tableData, 'AncestralTrialHelpView:initView')
            if not table_is_empty(_infoData) then
                -- 表头
                local _tableTitle = AncestralTrialHelpTableTitle.create()
                _mainNode:addChild(_tableTitle)
                _height = _height + 10 + _tableTitle.m_root:getContentSize().height
                _tableTitle:setPositionY(-_height)

                local _score = BattlefieldController.getInstance().v_ancestralSelfScore
                local _isSkill = (pos == POS_ANCESTRAL_SCORE and v.des == "war_trial_skill")
                -- 内容
                for i=1,#_tableData do
                    if _isSkill then
                        _tableData[i].scoreMode = true
                        local _point = tonumber(_tableData[i].Bonus_points) or 0
                        _tableData[i].isGain = (_score >= _point)
                    end
                    local _cell = AncestralTrialHelpTableCell.create(_tableData[i])
                    _mainNode:addChild(_cell)
                    _height = _height + _cell.m_root:getContentSize().height
                    _cell:setPositionY(-_height)
                end
                _height = _height + 10
            end
        end
    end

    _scrollView:addChild(_mainNode)
    _mainNode:setPosition(cc.p(0, _height))
    _mainNode:setAnchorPoint(cc.p(0, 1))
    _scrollView:setContentSize(cc.size(_viewSize.width, _height))
    if _viewSize.height > _height then
        _scrollView:setContentOffset(cc.p(0, _height / 2))
        _scrollView:setTouchEnabled(false)
    else
        _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
    end

    -- 加载视频
    self.ui.m_nodeVideo:setVisible(pos == POS_ANCESTRAL_VIDEO)
    local _videoUrl = BattlefieldController.getInstance().v_ancestralSetting['k6']
    if pos == POS_ANCESTRAL_VIDEO and _videoUrl then
        local _realSize = cc.Director:getInstance():getOpenGLView():getFrameSize()
        local _winSize = cc.Director:getInstance():getIFWinSize()
        local _scale = _realSize.width / _winSize.width

        local _x = self.ui.m_nodeVideo:getPositionX()
        local _y = self.ui.m_nodeVideo:getPositionY()
        local _w = self.ui.m_nodeVideo:getContentSize().width * _scale
        local _h = self.ui.m_nodeVideo:getContentSize().height * _scale
        if CCCommonUtilsForLua:isIosAndroidPad() then
            _w = _w * 2.4
            _h = _h * 2.4
        end
        local _p = self.ui.m_nodeVideo:getParent():convertToWorldSpace(cc.p(_x, _y))
        
        local _frameX = _p.x * _scale
        local _frameY = _realSize.height - _p.y * _scale
        -- 根据语音和屏幕宽拼接视频地址
        local _curLanguage = LocalController:call("getLanguageFileName")
        if _curLanguage=='zh_CN' or _curLanguage=='zh_TW' then
            _curLanguage = 'cn'
        else
            _curLanguage = 'en'
        end
        local _videoSize = 640
        local _screenWidth = math.max( _realSize.width,_winSize.width )
        for i,v in ipairs({640, 864, 1280, 1920}) do
            if _screenWidth >= v then
                _videoSize = v
            else
                break
            end
        end
        _videoUrl = string.format(_videoUrl, tostring(_curLanguage), tostring(_videoSize))
        Dprint("AncestralTrialHelpView:initView",_x, _y, _w, _h, _realSize.width, _realSize.height, LocalController:call("getLanguageFileName"))
        Dprint("AncestralTrialHelpView:initView", _frameX, _frameY, _p.x, _p.y)
        Dprint("AncestralTrialHelpView:initView",_videoUrl)
        GlobalData:call("playVideo", _videoUrl, cc.rect(_frameX, _frameY, _w, _h))
    end
    -- 视频流畅度投票
    if pos == POS_ANCESTRAL_VIDEO and CCCommonUtilsForLua:isFunOpenByKey("war_trial_vote") then
        self.ui.m_nodeVote:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnVote, getLang('137804'))		--137804=投票
        self.ui.m_btnVote:setEnabled(BattlefieldController.getInstance().v_ancestralVote.state == 0)
    else
        self.ui.m_nodeVote:setVisible(false)
    end
	return true
end

function AncestralTrialHelpView:onEnter(  )
	registerScriptObserver(self, self.onCloseButtonClick, 'AncestralTrialMainUI:onCloseButtonClick')
end

function AncestralTrialHelpView:onExit(  )
    unregisterScriptObserver(self, 'AncestralTrialMainUI:onCloseButtonClick')
end

-- 点击关闭
function AncestralTrialHelpView:onCloseButtonClick(  )
    if self.v_pos == POS_ANCESTRAL_VIDEO then
        Dprint("AncestralTrialHelpView:onCloseButtonClick")
        GlobalData:call("stopVideo")
    end
	PopupViewController:call("removePopupView", self)
end

-- 点击投票
function AncestralTrialHelpView:onClickBtnVote(  )
    Dprint("AncestralTrialHelpView:onClickBtnVote")
    self:onCloseButtonClick()
    local view = Drequire("game.Battlefield.AncestralTrialVoteView"):create()
    PopupViewController:addPopupView(view)
end

function AncestralTrialHelpView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialHelpView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        if self.ui.m_nodeVote:isVisible() then
            if (not isTouchInside(self.ui.m_bgVote, self.touchBeganX, self.touchBeganY)) then
                self:onCloseButtonClick()
            end
        else
            self:onCloseButtonClick()
        end
	end
end

return AncestralTrialHelpView