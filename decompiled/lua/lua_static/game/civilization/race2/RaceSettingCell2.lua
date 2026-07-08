--[[ 
    新选文明单元格
    2019.7.11   Awen
 ]]
local RaceSettingCell2 = class("RaceSettingCell2", function() return cc.Layer:create() end)

function RaceSettingCell2:create(idx)
    local ret = RaceSettingCell2.new()
    Drequire("game.civilization.race2.RaceSettingCell2_ui"):create(ret)
    ret:initView()
    return ret
end

function RaceSettingCell2:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function RaceSettingCell2:refreshCell(info , idx)
    -- dump(info, 'RaceSettingCell2:refreshCell')
    self.v_data = info
    self.v_type = atoi(info.type)
    local _sprFrame = CCLoadSprite:call("getSF", string.format("civ2_%s.png", info.type))
    if _sprFrame then
        self.ui.m_spr:setSpriteFrame(_sprFrame)
    end
    self.ui.m_nodeSel:setVisible(info.isSelect)
end

-- 刷新选择状态
function RaceSettingCell2:refresh(data)
    if data then
        local id = tolua.cast(data,"CCInteger"):getValue()
        self.ui.m_nodeSel:setVisible(self.v_type > 0 and self.v_type == id)
    end
end

function RaceSettingCell2:onEnter()
    registerScriptObserver(self, self.refresh, "RaceSettingCell2:refresh")
end

function RaceSettingCell2:onExit()
    unregisterScriptObserver(self, "RaceSettingCell2:refresh")
end

function RaceSettingCell2:onTouchBegan(x, y)
    Dprint("RaceSettingCell2:onTouchBegan. x="..x..'  y='..y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if touchInside(self.ui.m_spr, x, y) then
        return true
    end
    return false
end

function RaceSettingCell2:onTouchMoved(x, y)
    -- Dprint("RaceSettingCell2:onTouchMoved. x="..x..'  y='..y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function RaceSettingCell2:onTouchEnded(x, y)
    -- Dprint("RaceSettingCell2:onTouchEnded ")
    if self.touchMoved then
        return 
    end
    
    if touchInside(self.ui.m_spr, x, y) then
        self.v_data.parent:onClickItem(self.v_data.type)
    end
end

return RaceSettingCell2