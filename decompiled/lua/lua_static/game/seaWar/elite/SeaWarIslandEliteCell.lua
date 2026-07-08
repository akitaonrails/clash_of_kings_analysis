-- 新海域 海岛精英玩家cell
local SeaWarIslandEliteCell = class("SeaWarIslandEliteCell", function() return cc.Layer:create() end)

function SeaWarIslandEliteCell:create()
    local view = SeaWarIslandEliteCell.new()
    Drequire("game.seaWar.elite.SeaWarIslandEliteCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarIslandEliteCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarIslandEliteCell:refreshCell( data, idx )
    self.data = data
    self.type = atoi(self.data.type)
    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
   
    if self.type == 1 then
        local sf = utils.getSafeSpriteFrame(self.data.rIcon,"blankFrame.png")
        self.ui.m_sprRank:setSpriteFrame(sf)
        self.ui.m_titleTxt:setString(getLang(self.data.title))
        self.ui.m_arrow:setRotation(self.data.open and 90 or 0)
        if self.data.maxNum then
            self.ui.m_numTxt:setString(string.format("%d/%d", atoi(self.data.nowNum), atoi(self.data.maxNum)))
            self.swCtrl:setIsEliteCanUp(atoi(self.data.nowNum), atoi(self.data.maxNum))
        else
            self.ui.m_numTxt:setString(string.format("%d", atoi(self.data.nowNum)))
        end
    else
        self:setMemberData(data.data)
    end
end

function SeaWarIslandEliteCell:setMemberData(data)
    local nowAuth = 0
    for k=1, 5 do 
        if table.isNilOrEmpty(data[k]) then
            self.ui["m_nodePlayer" .. k]:setVisible(false)
        else
            nowAuth = data[k].nowAuth
            self.ui["m_nodePlayer" .. k]:setVisible(true)
            self.ui["m_headIcon" .. k]:removeAllChildren()
            local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", data[k].u_info.pic)
            local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
            icon:setScale(0.48)
            self.ui["m_headIcon" .. k]:addChild(icon)
            self.ui["m_powerValue" .. k]:setString(CC_ITOA_K(atoi(data[k].u_info.power)))
            self.ui["m_nameTxt" .. k]:setString(string.format("(#%s)%s", data[k].u_info.sid, data[k].u_info.name))

            -- 海岛之王居中
            self.ui.m_nodePlayer1:setPositionX( nowAuth == 4 and 320 or 65)
        end
    end
end

function SeaWarIslandEliteCell:jugdeHeadTouch(x, y) 
    local touchIndex = 0
    for k=1, 5 do
        if self.ui["m_nodePlayer" .. k]:isVisible()
        and touchInside(self.ui["m_clickNode" .. k], x, y) then
            touchIndex = k
            break
        end
    end
    return touchIndex
end

function SeaWarIslandEliteCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.type == 2 and self:jugdeHeadTouch(x, y) > 0 then
        return true
    end
    return false
end

function SeaWarIslandEliteCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function SeaWarIslandEliteCell:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end
    
    if self.type == 2 then
        local touchIndex = self:jugdeHeadTouch(x, y)
        if self.data.data[touchIndex] then
            local view = Drequire("game.seaWar.elite.SeaWarIslandEliteInfoView"):create(self.data.data[touchIndex])
            PopupViewController:addPopupView(view)
        end
    end
end

return SeaWarIslandEliteCell