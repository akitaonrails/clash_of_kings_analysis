--英雄BP任务cell
local GameChessStoreCell = class("GameChessStoreCell", function () return CCTableViewCell:new() end)

function GameChessStoreCell:create()
  
	local cell = GameChessStoreCell.new()
    Drequire("game.GameChess.GameChessStoreCell_ui"):create(cell)
    
    return cell	
end
function GameChessStoreCell:ctor()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self.prices = {}
end
	
function GameChessStoreCell:refreshCell(ids, idx)
    self.ids = ids
    
    for i=1,2 do
      local itemId = self.ids[i]
      local info = self.ctrl.storeData[itemId] 
      self.ui["m_node"..i]:setVisible(info ~=nil)
      if info then
        local iconNode = self.ui["m_iconNode"..i]
        iconNode:removeAllChildren()
      
        LibaoCommonFunc.createItemInfoShow(info,  iconNode, 76, nil, nil, nil, true)
        self.ui["m_numLabel"..i]:setString(info.num)
        local desc = getLang(CCCommonUtilsForLua:getPropById(tostring(info.itemId), "description"))
        self.ui["m_lbDesc"..i]:setString(desc)
        self.ui["m_lbPrice"..i]:setString(info.price)
        self.ui["m_lbLimit"..i]:setVisible(info.maxNum > 0)
        if info.maxNum > 0  then
            self.ui["m_lbLimit"..i]:setString(table.concat({info.nowBuyNum,"/",info.maxNum}))
        end
       
       end
    end
end


function GameChessStoreCell:onEnter(  )
   
end

function GameChessStoreCell:onExit(  )
    
end
-- 点击购买
function GameChessStoreCell:onClickBtnBuy(pSender,type)	
    local tag = pSender:getTag()
    if tag > 2 or tag < 1 then return end
    local itemId = self.ids[tag]
   
    local price = self.ctrl.storeData[itemId].price
    if self.ctrl.storeCoin >=   price then
       self:popUseItemSelect(itemId,price)
    else
        LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
    end
end
function GameChessStoreCell:popUseItemSelect(itemId,price)
    local count = math.floor(self.ctrl.storeCoin/price)
    local  data = {}
     data.itemId = itemId
     data.minNum = math.min(count,1)
     data.maxNum = count
     data.content = "52045220"
     data.contentNum =  price
     data.btn1Name = getLang("221098")
     data.btn2Name = getLang("153553")
 
     data.okCallBack = function (num)
           local curView = PopupViewController:call("getCurrentPopupView")  
             PopupViewController:call("removePopupView", curView)
             self.ctrl:reqBuy(itemId,num)
         end
 
     data.cancelCallBack = function ( ... )		
         local curView = PopupViewController:call("getCurrentPopupView")  
           PopupViewController:call("removePopupView", curView)
         end
 
     local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
     PopupViewController:addPopupView(view)     
   
 end

return GameChessStoreCell