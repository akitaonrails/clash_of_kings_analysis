-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 许愿展示

local ChristmasGiftChoose = class("ChristmasGiftChoose", PopupBaseView)

function ChristmasGiftChoose:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftChoose.ccbi",0,nil,true)
    self:initView(params)
end

function ChristmasGiftChoose:initView(params)
    self:registerTouchFuncs()
    self.ui.m_titleTxt:setString(getLang("9461659"))  -- 9461659=七周年快乐
    self.ui.m_nameTxt:setString(getLang('9461551', params.title))
    self.ui.m_blessTxt:setString(params.info)
    self.m_data = params.data

    -- self:initAnimAndParNode()
end

function ChristmasGiftChoose:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

--特殊特效动画在这里添加
function ChristmasGiftChoose:initAnimAndParNode()
	local animaObj = utils.createSpine( 'ChristmasGiftInput_face', 'animation' )
    if animaObj then
        self.ui.m_sprBg:setVisible(false)
        self.ui.m_animNode:removeAllChildren()
		self.ui.m_animNode:addChild(animaObj)
	end
end

function ChristmasGiftChoose:closeSelf( )
    if not table.isNilOrEmpty(self.m_data) then
        if self.m_data.isShow == '0' and not string.isNilOrEmpty(self.m_data.userVow) then
            self:getMgrIns():reqScore('1')
        end
    end
    PopupViewController:call('removePopupView', self)
end

function ChristmasGiftChoose:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function ChristmasGiftChoose:onTouchMoved(x, y)
end

function ChristmasGiftChoose:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

return ChristmasGiftChoose