--战技书 主界面cell
local BattleBookMainCell = class("BattleBookMainCell", function () return CCTableViewCell:new() end)


local BattleBookConst = require("game.BattleBook.BattleBookConst")
function BattleBookMainCell:create()
    local cell = BattleBookMainCell.new()
    Drequire("game.BattleBook.BattleBookMainCell_ui"):create(cell, 0)
    cell:registerTouch()
    return cell
end

function BattleBookMainCell:refreshCell(bookUuids, idx)
    self.bookUuids = bookUuids
    self.idx = idx 
    self.touchIdx = 0

    for i=1,3 do
        local bookUuid = bookUuids[i]
        self.ui["m_node"..i]:setVisible(bookUuid ~= nil)
        if bookUuid then
           self.ui["m_nodeBook"..i]:removeAllChildren()
           local bookItem = Drequire("game.BattleBook.BattleBookItem"):create(bookUuid)
            self.ui["m_nodeBook"..i]:addChild(bookItem)
            self.ui["m_nodeBook"..i]:setVisible( bookUuid ~= "" or self:isAdd(i))

            if idx == 0 and i == 1 then 
                LuaScriptGuideController:getInstance():addUI("SkillBook_INF_1", bookItem)
            end

            self.ui["m_nodeui"..i]:setVisible(bookUuid ~= "")
            self.ui["m_bookAdd"..i]:setVisible(self:isAdd(i))
            if bookUuid ~= "" then
                BattleBookCtl.getInstance():setBookUI({s9Pro = self.ui["m_sprPro"..i],
                lbName=self.ui["m_lbName"..i]},bookUuid)
            end
        end

    end
end
function BattleBookMainCell:isAdd(i)
   
    local len = # BattleBookCtl.getInstance():getCreateBookUuid()
    local index =  self.idx * 3 + i
    return len + 1 == index and  self.bookUuids[i] == ""
end
function BattleBookMainCell:registerTouch(  )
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

function BattleBookMainCell:onTouchBegan( x,y )
    self.touchIdx = 0
    for i=1,3 do
        if  self.ui["m_node"..i]:isVisible() and touchInside( self.ui["m_bookGray"..i], x, y) then
            self.startTouchPt = cc.p(x, y)
            self.touchIdx = i
            return true
        end
    end
    return false
end
function BattleBookMainCell:onTouchEnded(x,y)
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    if self.touchIdx > 0 then
        self:touchBook(self.touchIdx)
    end
end
function BattleBookMainCell:touchBook(touchIdx)
    local bookUuid = self.bookUuids[touchIdx]
    if bookUuid ~= "" or self:isAdd(touchIdx) then
            --弹出升级界面
       local view = Drequire("game.BattleBook.BattleBookUpView"):create( bookUuid)
       PopupViewController:addPopupInView(view)
         
    end

end

function BattleBookMainCell:onClickRename(pSender, event)
    local tag = pSender:getTag()
    local bookUuid = self.bookUuids[tag]
    	-- 重命名
	local BattleBookRename = Drequire('game.BattleBook.BattleBookRename')
	local view = BattleBookRename:create(bookUuid, self.ui["m_lbName"..tag]:getString(),function ( id )
		if id == bookUuid then
            local bookInfo =  BattleBookCtl.getInstance():getBookInfoByUuid(id )
            self.ui["m_lbName"..tag]:setString(bookInfo.bookName)
        end
	end)
	PopupViewController:addPopupView(view)
end

function BattleBookMainCell:onEnter(  )
   
end
function BattleBookMainCell:onExit(  )
  
end



return BattleBookMainCell
