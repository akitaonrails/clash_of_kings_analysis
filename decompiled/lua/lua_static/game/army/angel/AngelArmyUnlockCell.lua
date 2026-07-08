--[[ 
    14级天使兵解锁消耗的资源单元格
    @author: Awen
    @date: 2020-08-05
 ]]
local AngelArmyUnlockCell = class("AngelArmyUnlockCell", function() return cc.Layer:create() end)

function AngelArmyUnlockCell:create()
    local view = AngelArmyUnlockCell.new()
    Drequire("game.army.angel.AngelArmyUnlockCell_ui"):create(view)
    return view
end

function AngelArmyUnlockCell:refreshCell(info, idx)
    self.info = info

    self.ui.m_nodePic:removeAllChildren();
    if info.picName then
        local pic = CCLoadSprite:createSprite(info.picName);
        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
        self.ui.m_nodePic:addChild(pic);
    end
    
    self.ui.m_labelName:setString(info.name);
    self.ui.m_labelValue:setString(string.format("%s",CC_CMDITOA(info.needValue)));
    
    if info.isEnough then
        self.ui.m_labelName:setColor(cc.c3b(255, 255, 255))
        self.ui.m_labelValue:setColor(cc.c3b(255, 255, 255))
        self.ui.m_sprYes:setVisible(true)
        self.ui.m_sprNo:setVisible(false)
        self.ui.m_btn:setVisible(false)
        self.ui.m_sprRect:setVisible(false)
    else
        self.ui.m_labelName:setColor(cc.c3b(255, 0, 0))
        self.ui.m_labelValue:setColor(cc.c3b(255, 0, 0))
        self.ui.m_sprYes:setVisible(false)
        self.ui.m_sprNo:setVisible(true)
        self.ui.m_btn:setVisible(true)
        self.ui.m_sprRect:setVisible(true)

        local fade_out = cc.FadeOut:create(0.5)
        local fade_in = cc.FadeIn:create(0.5)
        local seq = cc.Sequence:create(fade_out, fade_in)
        self.ui.m_sprRect:runAction(cc.RepeatForever:create(seq))
    end
end

function AngelArmyUnlockCell:onClickBtn()
    if self.info.type == 1 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BatchBuyItemView"), "name")
        dict:setObject(CCString:create(self.info.itemId), "itemId")
        dict:setObject(CCString:create(self.info.needValue), "value")
        LuaController:call("openPopViewInLua", dict)
    else
        local UseResToolView = Drequire("game.CommonPopup.UseResToolView")
        PopupViewController:addPopupInView(UseResToolView:create(self.info.itemId))
    end
end

return AngelArmyUnlockCell