---新服助力 礼包
local RebateAreaLibaoView = class("RebateAreaLibaoView", function ()
    return cc.Layer:create()
end)

local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function RebateAreaLibaoView:ctor(createView,ctl) 
     self:setContentSize(createView)
     self.controller = ctl
end

function RebateAreaLibaoView:create(createView,ctl)
    local node = RebateAreaLibaoView.new(createView,ctl)
    if node:initNode() then return node end
end

function RebateAreaLibaoView:initNode( )
    if #self.controller.libaoId <= 0 then 
        return true 
    end
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
     --dump(GoldExchangeList,"GoldExchangeList-----")
    local goldItem 
    for i, libaoId in ipairs(self.controller.libaoId) do
       goldItem =  GoldExchangeList[libaoId] 
       if goldItem then
          break
       end
    end
    if not goldItem then return true end
    --创建礼包
    self.cell = Drequire("game.LiBao.LibaoCommonView_V1").new():create({
               showType = 1,
              viewSize = self:getContentSize(), 
              itemData =  goldItem,
              index = 1
              },self)
    self:addChild( self.cell)
    return true
end
function RebateAreaLibaoView:refreshLibao( libaoData,pageIndex )

   if not self.cell then return end
    self.cell:refresh({
        itemData = libaoData,
        index = 1
        })
 
end

function RebateAreaLibaoView:refreshUI()
    -- body
    local lastBuyLibao = ModifyLibaoMgrInst:recLastBuyLiabo()
    local sg = ModifyLibaoMgrInst:getSameGroupData(lastBuyLibao)
    if  table.isNilOrEmpty(sg) then
        return
    else
        lastBuyLibao = sg[1]
    end
    self:refreshLibao(lastBuyLibao)
    ModifyLibaoMgrInst:resetPriceGroupIdx()
end

function RebateAreaLibaoView:onEnter( )
	
   
    registerScriptObserver(self, self.refreshUI, "GoldExchange.Change.end.v1")
  
  
end

function RebateAreaLibaoView:onExit( )
      
	  unregisterScriptObserver(self, "GoldExchange.Change.end.v1")

end




return RebateAreaLibaoView
