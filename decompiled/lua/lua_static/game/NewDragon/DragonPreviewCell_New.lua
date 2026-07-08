local DragonPreviewCell_New = class("DragonPreviewCell_New", function()
        return cc.Layer:create()
    end
)
DragonPreviewCell_New.__index = DragonPreviewCell_New

local Drequire = Drequire
------------------------------------------ DragonPreviewCell_New Start --------------------------------------------

function DragonPreviewCell_New:create(idx)
	local view = DragonPreviewCell_New.new()
    Drequire("game.NewDragon.DragonPreviewCell_New_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DragonPreviewCell_New:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.isSelect = false
    return true
end

function DragonPreviewCell_New:refreshCell(info, idx)
    self.skillId = info.skillId
    self.rootView = info.rootView
    MyPrint("DragonPreviewCell_New:refreshCell skillId is "..tostring(self.skillId))
    local pic = CCCommonUtilsForLua:call("getIcon", self.skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 99, true)
    local quality = CCCommonUtilsForLua:call("getPropById", self.skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 99, true)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(sprBg)
    self.ui.m_picNode:addChild(spr)

    if self.skillId == self.rootView.m_selectSkillId then
        self.ui.m_baseNode:setScale(1.0)
        self.ui.m_lock:setVisible(false)
    end
end

function DragonPreviewCell_New:setSelect(ref)
    MyPrint("DragonPreviewCell_New:setSelect")
    if ref == nil then
        return
    end

    local skillId = ref:getCString()
    if skillId == self.skillId and self.isSelect then
        self.ui.m_baseNode:setScale(1.0)
        self.ui.m_lock:setVisible(false)
    else
        self.ui.m_baseNode:setScale(0.8)
        self.ui.m_lock:setVisible(true)
    end
end

function DragonPreviewCell_New:onEnter()
    registerScriptObserver(self, self.setSelect, "dragonPreviewCell_touched")
end

function DragonPreviewCell_New:onExit()
    unregisterScriptObserver(self, "dragonPreviewCell_touched")
end

function DragonPreviewCell_New:onTouchBegan(x, y)
    self.m_touchPos = ccp(x,y)
    if touchInside(self.ui.m_touch, x, y) then
        self.isMove = false
        return true
    end
    return false
end

function DragonPreviewCell_New:onTouchMoved(x, y)
    if touchInside(self.ui.m_touch, x, y) then
        local moveDis = math.abs(self.m_touchPos.x - x)
        if moveDis > 20 then
            self.isMove = true
        end
    end
end

function DragonPreviewCell_New:onTouchEnded(x, y)
    if not self.isMove and touchInside(self.ui.m_touch, x, y) then
        if not self.isSelect then
            MyPrint("DragonPreviewCell_New:onTouchEnded self.skillId is "..self.skillId)
            self.ui.m_baseNode:setScale(1.0)
            self.ui.m_lock:setVisible(false)
            self.isSelect = true           
        else
            self.ui.m_baseNode:setScale(0.8)
            self.ui.m_lock:setVisible(true)
            self.isSelect = false
        end
        CCSafeNotificationCenter:call("postNotification", "dragonPreviewCell_touched", CCString:create(self.skillId))       
    end
end

return DragonPreviewCell_New