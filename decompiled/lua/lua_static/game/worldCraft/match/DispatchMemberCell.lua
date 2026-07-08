local DispatchMemberCell = class("DispatchMemberCell", cc.TableViewCell)


function DispatchMemberCell:ctor()
    Drequire("game.worldCraft.match.DispatchMemberCell_ui"):create(self, 0)
    self.ui.m_dispatchBtn:setSwallowsTouches(false)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function DispatchMemberCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_nameTxt:setString(info.name)
    self.ui.m_powerValue:setString(CC_CMDITOA(info.power))

    self.ui.m_headIcon:removeAllChildren()

    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
end

function DispatchMemberCell:onClickDispatch()
    if atoi(self.info.had) == 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000864"))
        return
    end

    if self.info.dispatchCb then
        self.info.dispatchCb(self.info.uid, self.info.name)
    end
end

return DispatchMemberCell