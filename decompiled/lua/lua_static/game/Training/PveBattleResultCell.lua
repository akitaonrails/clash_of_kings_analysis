local PveBattleResultCell = class("PveBattleResultCell", 
    function() 
        return cc.TableViewCell:create()
    end
)

PveBattleResultCell.__index = PveBattleResultCell


function PveBattleResultCell:create(data)
    MyPrint("-------call PveBattleResultCell:create -----")
    local view = PveBattleResultCell.new()
    if view:initBase(data) == true then
        return view
    end
    return nil
end

function PveBattleResultCell:initBase(data) 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroPveResultCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveBattleResultCell loadccb error")
        return false
    end

    MyPrint("PveBattleResultCell:initBase")
    self:addChild(nodeccb)  
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
     self:registerScriptHandler(onNodeEvent)
     self:setInfo(data)
    local layer = cc.Layer:create()
    self:addChild(layer, -1)
      local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    layer:setTouchEnabled(true)
    layer:registerScriptTouchHandler(onTouch)
    layer:setSwallowsTouches(false)
    return true
end

function PveBattleResultCell:setInfo( data )
    if data == nil then  
        return 
    end 
    dump(data,"PveBattleResultCell data ")
    self.id = data.value.itemId
    self.num = data.value.rewardAdd
    local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",self.id, "icon")..".png"

    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_picNode:removeAllChildren()
    self.m_picNode:addChild(headIcon)
    self.m_numLabel:setString(self.num)

    self:refreshCell(data)

end

function PveBattleResultCell:refreshCell( data,listNode)

    local itemData = {
                type = 0,
                itemId =  data.value.itemId,
                num =  data.value.rewardAdd
            }
            -- local icon_node = CCNode:create()
    local icon_node = CCNode:create()
    local iconSize = 85
    LibaoCommonFunc.createItemInfoShow(itemData, self.m_picNode, iconSize, nil, nil, nil, true,self.m_mainNode)
    MyPrint("PveBattleResultCell:refreshCell")
end

function PveBattleResultCell:onEnter( ... )

end

function PveBattleResultCell:onExit( ... )

end

function PveBattleResultCell:onTouchBegan(x, y)
    if isTouchInside(self.m_mainNode, x, y) then 
        MyPrint("PveBattleResultCell:onTouchBegan")
        return false
    end
    return false
end

function PveBattleResultCell:onTouchMoved(x, y)
    
end

function PveBattleResultCell:onTouchEnded(x, y)

end

return PveBattleResultCell