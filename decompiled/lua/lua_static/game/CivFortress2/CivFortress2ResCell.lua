--[[
    文明堡垒分城解锁资源单元格
    2018.11.21   Awen
]] 
local CivFortress2ResCell = class("CivFortress2ResCell", function()
    return cc.Layer:create()
end)

function CivFortress2ResCell:create(data)
    local ret = CivFortress2ResCell.new()
    Drequire("game.CivFortress2.CivFortress2ResCell_ui"):create(ret)
    if ret:initView(data) then
        return ret
    end
    return nil
end

function CivFortress2ResCell:initView(data)
    Dprint("CivFortress2ResCell:initView")
    self:setData(data)
    return true
end

function CivFortress2ResCell:setData( data )
    self.v_itemId = data.itemId
    self.v_parent = data.parent

    local _picName = nil
    local _name = nil
    local _isEnough = nil
    local _curResValue = nil
    if self.v_itemId == -1 then --文明积分
        _name = getLang('191040')    --191040=文明积分
        _curResValue = CivilizationController:getCivilizationScore()
        _isEnough = _curResValue >= data.needValue
    else
        _picName = CCCommonUtilsForLua:call("getResourceIconByType", self.v_itemId);
        _name = CCCommonUtilsForLua:call("getResourceNameByType", self.v_itemId);
        _isEnough = CCCommonUtilsForLua:call("isEnoughResourceByType", self.v_itemId, data.needValue);
        _curResValue = CCCommonUtilsForLua:call("getCurResourceByType", self.v_itemId);
    end

    self.ui.m_picNode:removeAllChildren();
    if _picName then
        local pic = CCLoadSprite:createSprite(_picName);
        Dprint("CivFortress2ResCell:setData", _picName)
    
        if(pic) then
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 40, true);
            self.ui.m_picNode:addChild(pic);
        end
    end
    
    self.ui.m_nameLabel:setColor(cc.c3b(255, 255, 255))
    self.ui.m_nameLabel:setString(_name);

    self.ui.m_valueLabel:setColor(cc.c3b(255, 255, 255))
    self.ui.m_valueLabel:setString(string.format("%s",CC_CMDITOA(data.needValue)));
    
    if (_isEnough) then
        self.ui.m_yesSprite:setVisible(true)
        self.ui.m_noSprite:setVisible(false)
        self.ui.m_btnGet:setVisible(false)
    else 
        self.ui.m_yesSprite:setVisible(false)
        self.ui.m_noSprite:setVisible(true)
        if self.v_itemId == -1 then  --文明积分
            self.ui.m_btnGet:setVisible(false)
        else
            self.ui.m_btnGet:setVisible(true)
            self.ui.m_btnLabel:setString(getLang("102153"))    --102153=获得更多
        end
        
        self.ui.m_valueLabel:setColor(cc.c3b(255,0,0))

        self.v_parent.ui.m_btnUnlock:setEnabled(false)
    end
end

-- 点击获取更多
function CivFortress2ResCell:onClickBtnGet(  )
    local view = require("game.CommonPopup.UseResToolView"):create(self.v_itemId)
    PopupViewController:addPopupInView(view)
    self.v_parent:onClickBtnClose()
end

return CivFortress2ResCell