local RebateAreaMainViewCtr = class("RebateAreaMainViewCtr")

-----------------------消息协议-----------------------------


-----------------------消息协议-end----------------------------



local   RebateAreaMainInstance =  RebateAreaMainInstance or nil
function RebateAreaMainViewCtr.getInstance()
	if  RebateAreaMainInstance == nil then
		 RebateAreaMainInstance = RebateAreaMainViewCtr.new()
	end
	return RebateAreaMainInstance
end
function RebateAreaMainViewCtr.purge()
    RebateAreaMainInstance = nil
end

function RebateAreaMainViewCtr:ctor()
       
end


function RebateAreaMainViewCtr:getData()
    -- body

    
   local data = 
    {
      {
           
           isSelect = false, 
	       	icon = "newServerIcon_3.png",
	       	title = "45005688",
	       	view = "game.activity.toNewServer.RebateArea.RebateAreaConfirmView",
            ctr = "game.activity.toNewServer.RebateArea.RebateNewServerCtr",
            isOpen = self:isNewServerOpen()
       },
       {
        isSelect = false,
         icon = "newServerIcon_5.png",
         title = "45005689",
         view = "game.activity.toNewServer.RebateArea.RebateAreaDayRewardView",
         ctr = "game.activity.toNewServer.RebateArea.RebateNewServerCtr",
         isOpen = self:isNewServerOpen()
       },
       {
            isSelect = false,
             icon = "newServerIcon_4.png",
             title = "45005690",
             view = "game.activity.toNewServer.RebateArea.RebateAreaLibaoView",
             ctr = "game.activity.toNewServer.RebateArea.RebateNewServerCtr",
             isOpen = self:isNewServerOpen()
        },



    }
    self.data = {}
   for i, v in ipairs(data) do
       -- body
       if v.isOpen then
          table.insert(self.data,v)
       end
   end
    
    
    return self.data

end

--新服助力 是否开启
function RebateAreaMainViewCtr:isNewServerOpen()
  return   ToNewServerController.getInstance().isNewServerOpen 
end
return RebateAreaMainViewCtr
