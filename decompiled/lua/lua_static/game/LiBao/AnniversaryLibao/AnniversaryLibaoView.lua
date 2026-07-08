local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local superClass = require("game.LiBao.LibaoCommonPopupView")
-- 首弹界面及右上礼包显示页面
local AnniversaryLibaoView = class("AnniversaryLibaoView",superClass)
AnniversaryLibaoView.__index = AnniversaryLibaoView

local libaoPngHeight = 570
function AnniversaryLibaoView:create(itemData, firstPageId)
	local view = AnniversaryLibaoView.new()
	itemData = require("game.LiBao.AnniversaryLibao.AnniversaryLibaoMgr").getInstance():getSpecLibao()
	if view:initView(itemData, firstPageId) == false then
		return nil
	end
  	return view
end

return AnniversaryLibaoView

