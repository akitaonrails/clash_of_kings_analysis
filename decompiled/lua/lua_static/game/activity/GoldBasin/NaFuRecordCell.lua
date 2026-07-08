-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-28 16:26:07
local NaFuRecordCell = class("NaFuRecordCell", cc.TableViewCell)

function NaFuRecordCell:ctor()
end
   

function NaFuRecordCell:create()
    local view = NaFuRecordCell.new()
    Drequire("game.activity.GoldBasin.NaFuRecordCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function NaFuRecordCell:onEnter()

end

function NaFuRecordCell:onExit()
  
end

function NaFuRecordCell:initView()

    return true
end

function NaFuRecordCell:refreshCell( info,idx )
	local t_time = tonumber(info.time) / 1000
	local time_str = os.date("%Y-%m-%d %H:%M:%S",t_time)
	self.ui.m_text1:setString(time_str)

	local has_gold = info.gold ~= "0"
	local dailogId = has_gold and "176903" or "176902"
	local gn = has_gold and info.gold or nil

	local toolinfo = ToolController:call("getToolInfoByIdForLua",tonumber(info.goodsId)) --//获取新手迁城道具
    if toolinfo then
    	local itemName = toolinfo:call("getName")
		self.ui.m_text2:setString(getLang(dailogId,itemName,info.goodsNum,info.luckyNumber,gn))
	end
end


return NaFuRecordCell