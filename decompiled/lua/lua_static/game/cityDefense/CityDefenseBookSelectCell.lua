--[[********************************************************************************************
 ***                                      COK - 守城阵法                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    守城阵法 战技书cell                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local  BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local CityDefenseBookSelectCell = class("CityDefenseBookSelectCell",function ( )
    return CCTableViewCell:create()
end)

function CityDefenseBookSelectCell:create()
    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
    local cell = CityDefenseBookSelectCell.new()
    Drequire("game.cityDefense.CityDefenseBookSelectCell_ui"):create(cell)
    cell:registerTouch()
    return cell
end
function CityDefenseBookSelectCell:refreshCell(infos, idx)
    self.infos = infos
    for i=1,4 do
       
        self.ui["m_node"..i]:setVisible(infos[i]~=nil)
        self.ui['m_onDefenseIcon'..i]:setVisible(false)
        if infos[i] then
            local bookUuid = infos[i].bookUuid
            self.ui["m_selectSpr"..i]:setVisible(infos[i].isSelect)
            self.ui["m_nodeBook"..i]:removeAllChildren()
            local bookItem = Drequire("game.BattleBook.BattleBookItem"):create(bookUuid)
            self.ui["m_nodeBook"..i]:addChild(bookItem)
            bookItem:setPosition(ccp(85,97))
            BattleBookCtl:setBookUI({lbName = self.ui["m_nameLabel"..i],
            lbUse = self.ui["m_stateLabel"..i]},bookUuid)
            -- local bookInfo = BattleBookCtl:getBookInfoByUuid( bookUuid )
            -- -- if bookInfo.state == "1" then
            -- --     self.ui['m_onDefenseIcon'..i]:setVisible(true)
            -- -- end
        end
    end
    self.index = idx + 1
end
function CityDefenseBookSelectCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif  eventType == "ended" then
            self:onTouchEnded(x, y)
		end 
		
     end
     self.ui.m_touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(false)
end
function CityDefenseBookSelectCell:onTouchBegan( x,y )
    self.touchIdx = 0
    for i=1,4 do
        if  self.ui["m_node"..i]:isVisible() and touchInside( self.ui["m_nodeBook"..i], x, y) then
            self.startTouchPt = cc.p(x, y)
            self.touchIdx = i
            return true
        end
    end
    return false
end
function CityDefenseBookSelectCell:onTouchEnded(x,y)
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    if self.touchIdx > 0 then
        self:touchBook(self.touchIdx)
    end
end
function CityDefenseBookSelectCell:touchBook(idx)
    local heroId = self.infos[idx].heroId
    if heroId and not self:canOperateHero(heroId) then
       return
    end

    local bookInfo = BattleBookCtl:getBookInfoByUuid( self.infos[idx].bookUuid )

    local tip = self.ui["m_stateLabel"..idx]:getString()
    if tip ~= "" and  self.infos[idx].isSelect == false and bookInfo.state ~= "1" then
          --没有选中
          CCCommonUtilsForLua:call("flyHint", "", "", tip)
          return
    end
    BattleBookCtl:getEvent('msg_BattleBook_select'):emit({index = self.index,touchIdx = idx})
end
function CityDefenseBookSelectCell:canOperateHero(heroId)
    -- 是否可操作英雄 空闲、驻守、官职情况可操作
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if heroInfo then
        
        -- 671837=该英雄出征中，无法执行此操作。
        -- 671838=该英雄被俘虏中，无法执行此操作。
        -- 671839=该英雄已死亡，无法执行此操作。
        local dialog 
        local excludes = {
            [HeroState.March] = '671837', -- 出征
            [HeroState.Captured] = '671838', -- 被俘虏
            [HeroState.Dead] = '671839', -- 死亡
        }
        dialog = excludes[heroInfo.state] 
        if dialog then
            CCCommonUtilsForLua:call("flyHint","","",getLang(dialog))
            return false
        end
    end
    return true
end

return CityDefenseBookSelectCell
