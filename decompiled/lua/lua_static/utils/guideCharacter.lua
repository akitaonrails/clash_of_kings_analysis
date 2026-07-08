-- @Author: tangwen
-- @Desc:   指引弹框带人物
-- @Note:   None

local guideCharacter = class("guideCharacter",cc.Node)
utils.guideCharacter = guideCharacter

function guideCharacter:ctor(characterRes, content_txt_arr, title)
    characterRes = characterRes or "guide_woman.png"
    content_txt_arr = content_txt_arr or {}

    self.m_content_txt_arr = content_txt_arr
    self.m_contentLen = #content_txt_arr

    self.m_curIdx = 1
    self.m_moveActTag = 1
    utils.loadCCB( self, 'ccbi/guideCharacter.ccbi' )

    local sprName = CCCommonUtilsForLua:getFileName(characterRes)
    local sprFile = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", sprName)..".png"
    if sprFile ~= "guide_woman.png" then
        local sf = utils.getSafeSpriteFrame( sprFile, 'blankFrame.png' )
        self.m_chaSpr:setSpriteFrame(sf)
    end

    self.m_oriPosition = cc.p(self.m_icon2Node:getPosition(  ))
    self:setShow(false)

    self.m_name2Text:setString( string.isNilOrEmpty( title ) and '' or title )
    self.m_content2Text:setString( string.isNilOrEmpty(content_txt_arr[1]) and '' or content_txt_arr[1] )

    local scene = CCDirector:sharedDirector():getRunningScene()
    scene:addChild(self)
end

function guideCharacter:getHandAct(  )
    local secs = {}
    table.insert(secs,cc.DelayTime:create(0.3))
    table.insert(secs,cc.MoveTo:create(0.5,self.m_oriPosition))
    table.insert(secs,cc.CallFunc:create(function (  )
        self.m_txt2Node:setVisible( true )
    end))
    return cc.Sequence:create(secs)
end

function guideCharacter:tryCleanAct(  )
    if self.m_icon2Node and self.m_icon2Node:getActionByTag(self.m_moveActTag) then
        self.m_icon2Node:stopActionByTag(self.m_moveActTag)
    end
    self.m_icon2Node:setPosition(self.m_oriPosition)
    self:stopAllActions()
end

function guideCharacter:setShow( isShow,hideTime,cleanFlag )
    self:tryCleanAct()
    self:setVisible(isShow)

    if isShow then
        self.m_curIdx = 1
        self.m_txt2Node:setVisible( false )
        self.m_icon2Node:setPositionX( -550 )
        local act = self:getHandAct()
        self.m_icon2Node:runAction(act)

        if hideTime then
            self:runAction(utils.getDelayAction(hideTime,function (  )
                self:setShow(false,nil,true)
            end))
        end
    else
        if cleanFlag then
            self:removeFromParent( true )
        end
    end
end

function guideCharacter:onAtkClick( pSender,pEvent )
    self.m_curIdx = self.m_curIdx + 1
    if self.m_contentLen < self.m_curIdx then
        self:setShow(false,nil,true)
    else
        local content_txt_arr = self.m_content_txt_arr
        self.m_content2Text:setString( string.isNilOrEmpty(content_txt_arr[self.m_curIdx]) and '' or content_txt_arr[self.m_curIdx] )
    end
end

return guideCharacter