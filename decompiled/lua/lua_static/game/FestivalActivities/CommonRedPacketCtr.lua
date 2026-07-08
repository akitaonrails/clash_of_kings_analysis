----------------
--通用红包 领取查看 控制类  
--领取 redEnvelope.reward
--查看 redEnvelope.info
----------------
local CommonRedPacketCtr = class("CommonRedPacketCtr")


local   CommonRedPacketCtrInstance = nil

local CommonRedPacketCtrInstance = CommonRedPacketCtrInstance or nil
function CommonRedPacketCtr.getInstance()
	if CommonRedPacketCtrInstance == nil then
		CommonRedPacketCtrInstance = CommonRedPacketCtr.new()
	end
	return CommonRedPacketCtrInstance
end

function CommonRedPacketCtr:ctor()
  
     
end
--查看红包
function CommonRedPacketCtr:reqInfo(rId)
    utils.requestServer( 'redEnvelope.info', 
    {{"id",CCInteger:create(rId)}}, nil, function ( tbl )
      self:parseData(tbl)
     
    end )
end
--领红包
function CommonRedPacketCtr:reqReward(rId)
  utils.requestServer( 'redEnvelope.reward', 
  {{"id",CCInteger:create(rId)}}, nil, function ( tbl )
  
      self:parseData(tbl.refresh,true)
  end )
end

function CommonRedPacketCtr:openGetRedPacket(data)
    self.data = data
    local str = string.split(data.id,"#")
    local id = str[2] or ""
    if data.isViewOnly == 1 then
      --查看红包
       self:reqInfo(id)
    else
      -- 领红包
       self:reqReward(id)
    end
  
end
--将查看红包数据 领取红包数据  发送给聊天组
function CommonRedPacketCtr:parseData(tbl,isGetRedP)
  --聊天组的红包状态 0-以领取  1- 未领取 2-红包被抢光 3-红包到期
  local status = tbl.envelopeInfo.status or ""
  local uid = table.concat({ self.data.id,"_", self.data.server,"|",status})
  ChatController:call("postRedPackageGotUids", uid)

    local json = require("CommonLib.dkjson")
	  local info = json.encode(tbl)
	  ChatController:call("notifRedPacketReceiveDetailData", 6,info)
end


return CommonRedPacketCtr