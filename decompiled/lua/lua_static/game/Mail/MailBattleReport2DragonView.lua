--[[ 
	新战报-龙界面
	2019.10.29	Awen
 ]]
local MailBattleReport2DragonView = class("MailBattleReport2DragonView", function() return PopupBaseView:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

----------------------------------------------- 
-- 龙技能单元格
local MailBattleReport2DragonCell = class("MailBattleReport2DragonCell", function() return cc.Layer:create() end )

function MailBattleReport2DragonCell.create(data)
    local ret = MailBattleReport2DragonCell.new()
    ret:initView(data)
    return ret
end

function MailBattleReport2DragonCell:initView(data)
    Dprint('MailBattleReport2DragonCell:initView')
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_DragonCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end
    self:addChild(nodeccb)
    
    if data.skillId then
        self.m_sprLock:setVisible(false)

        self.m_labelLevel:setString("Lv." .. data.level)

        local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", data.skillId, "icon") .. ".png"
        local _iconSpr = CCLoadSprite:createSprite(_iconName)
        self.m_nodePic:addChild(_iconSpr)

        local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", data.skillId, "name")
        self.m_labelName:setString(getLang(_nameId))

        self.m_nodeStar:removeAllChildren()
		local _curStar = atoi(data.strengthenLevel)
        for i = 1, 5 do
            local _sprName = i <= _curStar and 'icon_xingxing01.png' or 'icon_xingxing02.png'
			local _spr = CCLoadSprite:createSprite(_sprName)
			_spr:setPosition(cc.p((i - 1) * 20 + 8, 0))
			_spr:setScale(0.4)
			self.m_nodeStar:addChild(_spr)
		end
    end
end

----------------------------------------------- 
function MailBattleReport2DragonView.create(data)
    local view = MailBattleReport2DragonView.new()
    Drequire("game.Mail.MailBattleReport2DragonView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(data) then
        return view
    end
end
 
function MailBattleReport2DragonView:initView(data)
    if data and data.itemId then
        CCLoadSprite:call("doResourceByCommonIndex", 502, true)

        local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",data.itemId,"name")
        self.ui.m_labelName:setString(getLang(_nameId))

        local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", data.itemId, "head_icon") .. ".png"
        local _iconSpr = CCLoadSprite:createSprite(_iconName)
		CCCommonUtilsForLua:call('setSpriteMaxSize', _iconSpr, 105)
        self.ui.m_nodePic:addChild(_iconSpr)

        self.ui.m_labelLevel:setString("Lv." .. data.level)

        if data.skillInfo then
            self.ui.m_nodeList:removeAllChildren()
            local _scrollView = cc.ScrollView:create()
            local _viewSize = self.ui.m_nodeList:getContentSize()
            _scrollView:setViewSize(_viewSize)
            _scrollView:setPosition(CCPoint(0,0))
            _scrollView:setScale(1.0)
            _scrollView:ignoreAnchorPointForPosition(true)
            _scrollView:setDirection(1)
            _scrollView:setClippingToBounds(true)
            _scrollView:setBounceable(true)
            self.ui.m_nodeList:addChild(_scrollView)

            local _mainNode = cc.Node:create()
            local _cellHeight = 100
            for i,v in ipairs(data.skillInfo or {}) do
                local _cell = MailBattleReport2DragonCell.create(v)
                _mainNode:addChild(_cell)
                _cellHeight = _cell.m_root:getContentSize().height + 10
                _cell:setPosition(cc.p(45 + ((i - 1) % 3) * 160, -_cellHeight * (math.floor((i - 1) / 3) + 1)))
            end
            
            local _height = math.ceil(#data.skillInfo / 3) * _cellHeight
            _scrollView:addChild(_mainNode)
            _mainNode:setPosition(cc.p(0, _height))
            _mainNode:setAnchorPoint(cc.p(0, 1))
            _scrollView:setContentSize(cc.size(_viewSize.width, _height))
            _scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
        end
        return true
    end
end

-- 点击关闭
function MailBattleReport2DragonView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReport2DragonView:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function MailBattleReport2DragonView:onTouchMoved(x, y)
end

function MailBattleReport2DragonView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return MailBattleReport2DragonView