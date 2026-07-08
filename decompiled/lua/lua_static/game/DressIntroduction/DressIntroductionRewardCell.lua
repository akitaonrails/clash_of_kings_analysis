
local DressIntroductionRewardCell = class("DressIntroductionRewardCell", function()
    return cc.Layer:create()
end)

function DressIntroductionRewardCell:create()
    local ret = DressIntroductionRewardCell.new()
    require("game.DressIntroduction.DressIntroductionRewardCell_ui"):create(ret)
    return ret
end

function DressIntroductionRewardCell:refreshCell(info , idx)
	dump(info,"DressIntroductionRewardCell:refreshCell+++"..idx)
    if not info then 
        return
    end

    local function createCell(indx, score, icon, bufdes,curSkilLv)
    	self.ui.m_numLabel:setString(score)
    	local proxy = cc.CCBProxy:create()
	    local ccbiURL = "ccbi/DressIntroductionRewardIcon.ccbi"
	    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
	    if nodeccb == nil then
	        dump("DressIntroductionRewardIcon.ccbi loadccb error+++")
	        return false
	    else
	        dump("DressIntroductionRewardIcon.ccbi loadccb done+++")
	    end
	    self:addChild(nodeccb)
	    if icon and icon ~= "" then
		    local spr = CCLoadSprite:call("getSF", icon)
			if spr then
				local iconBg = CCLoadSprite:createSprite("flag_box.png")
				if iconBg then
					iconBg:setScale(0.7)
					self.m_iconNode:addChild(iconBg)
				end
				spr = CCLoadSprite:createSprite(icon)
				spr:setScale(0.34)
				self.m_iconNode:addChild(spr)
			end
		end
	  	nodeccb:setPosition(150,30+60*(indx-1))
	  	table.insert(self.ccbNodes, nodeccb)
	    self.m_desLabel:setString(bufdes)
    	self.ui.m_numLabel:setPositionY(30+60*(indx-1))
    	-- dump("myLv:"..self.myLv..",lv:"..curSkilLv)
	    if self.myLv == tonumber(curSkilLv) then
    		self.ui.m_numLabel:setColor(cc.c3b(255,255,255))
    		self.m_desLabel:setColor(cc.c3b(132,233,170))
    		self.ui.m_selectSprite:setVisible(true)
    	else
    		self.ui.m_numLabel:setColor(cc.c3b(147,147,147))
    		self.m_desLabel:setColor(cc.c3b(147,147,147))
    		self.ui.m_selectSprite:setVisible(false)
    	end
    end 

    if self.ccbNodes and #self.ccbNodes > 0 then
    	for k,node in pairs(self.ccbNodes) do
    		self:removeChild(node)
    	end
    end

	local bufCount = #info
	if bufCount == 0 then 
		dump("error:empty buf+++")
		bufCount = 1
		self.ui.m_numLabel:setPositionY(30)
	end
    self.ccbNodes = {}
    self.info = info
	self.myLv = DressIntroductionController.myCurrentLv
    self.ui.m_selectSprite:setPreferredSize(cc.size(520, 60*bufCount))
    self.ui.m_selectSprite:setVisible(false)

    for k, buffer in pairs(info) do
    	local tbl = string.split(buffer,";")
		if tbl and #tbl >=4 then 
			local buf = tbl[1]
			local icon = tbl[2]
			local score = tbl[3]
			local curSkilLv = tbl[4]
			createCell(k, score, icon..".png", buf,curSkilLv)
		end
    end
end


return DressIntroductionRewardCell