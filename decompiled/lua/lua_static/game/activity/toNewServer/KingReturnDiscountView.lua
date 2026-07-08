
local KingReturnDiscountView = class("KingReturnDiscountView", function()
    return cc.Layer:create()
end)

local CustomUtility = Drequire("Editor.CustomUtility")
function KingReturnDiscountView:create (viewSize)
    local view = KingReturnDiscountView.new()
    Drequire("game.activity.toNewServer.KingReturnDiscountView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnDiscountView:ctor ()
	MyPrint('KingReturnDiscountView:ctor')
	self.ctl = ToNewServerController.getInstance()
	self.discountCtl = self.ctl.discountCtl
	ToNewServerController.getInstance():sendGetRewardDetail()
end

function KingReturnDiscountView:initView ()
    self.showType = 83
    --dump("KingReturnDiscountView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    else
        dump("error:king return gift bg icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "banner.png")
        self.ui.m_pNodePic:setScale(1)
    end
    -- self.ui.m_pNodePic:addChild(spr)

    self.cellImg = {}
    CustomUtility:DoRes(11, true)
    local spec = CCCommonUtilsForLua:call("getPropById", "99041", "k1") --"1;daily_baoxiang1.png|2;baoxiang2.png|3;baoxiang3.png"
    local tbl = string.split(spec, '|')

    if tbl then
        for key, img in pairs(tbl) do
            if img ~= "" then
                local pair = string.split(img,';')
                if pair ~= "" then 
                    self.cellImg[#(self.cellImg)+1] = pair[2]
                end
            end
        end
    end
    self:processData()
    self:refreshView()
    
    self.ui.m_labelDesc:setString(_lang_1('176211', self.ctl.returnGold))

    return true
end

function KingReturnDiscountView:processData ()
    MyPrint('KingReturnDiscountView:processData ' .. self.showType)
    self.exchangeList = {}  --礼包数据
    -- if LiBaoController.getInstance():checkHasGoldItemByShowType(tostring(self.showType)) then
        self.exchangeList = LiBaoController.getInstance():getCurLiBaoMapInLua(tostring(self.showType))
        if #self.exchangeList == 0 then
            dump("exchangeList empty+++")
        end
    -- else
    --     dump("no li bao item for type+++:"..self.showType)
    -- end
    -- dump(self.exchangeList, "exchangeList before check+++")

    --礼包中的popup值是固定的100-199,200-299,300-399,分别表示3个礼包
    local popupTbl = {{popup="100", popup_end="199", titleDialog="176213"},
                      {popup="200", popup_end="299", titleDialog="176214"},
                      {popup="300", popup_end="399", titleDialog="176215"}}
    local function isLiBaoExisted (popup, popup_end)
    --     if #(self.exchangeList) < 1 then
    --         return false
    --     end
    --     for k, v in pairs(self.exchangeList) do
    --         if v.popup and (tonumber(v.popup) >= tonumber(popup)) and (tonumber(v.popup) <= tonumber(popup_end)) then
    --             dump(popup, "li bao item is existed+++")
                -- return true
        --     end
        -- end
        -- dump(popup, "li bao item not existed+++")
        return false
    end

    for k,v in pairs(self.exchangeList) do
    	-- dump(v, "self.exchangeList")
        if not isLiBaoExisted(v.popup, v.popup_end) then
        	-- dump(self.ctl.taskDataArr[5].tasks, "libao taskDataArr[5]")
        	local taskData
		    for k1,v1 in pairs(self.ctl.taskDataArr[5].tasks) do
		    	local payId = v1.rewardId
		    	if payId == v.id then
		    		taskData = v1
		    		break
		    	end
		    end
		    -- dump(taskData, 'libao taskData')

		    if taskData then
				v.task_id = taskData.task_id
				v.claimed = taskData.claimed
				v.target_num = taskData.target_num
				v.finish_num = taskData.finish_num
    	        v.canBuy = v.finish_num <= 0
        	    self.alreadyBuySomeone = true
            end
        end
    end

    if #(self.exchangeList) > 0 then
        local function sortByPopup(a,b)
            return tonumber(a.dollar) < tonumber(b.dollar)
        end
        table.sort(self.exchangeList, sortByPopup)

        local count = 1
        for k,v in pairs(self.exchangeList) do
            v.iconImage = self.cellImg[count]
            if v.iconImage == nil then 
                v.iconImage = "baoxiang3.png"
            end

            -- v.particles = sprTbl["spr"..count]
            -- if v.particles == nil then 
            --     v.particles = sprTbl["spr3"]
            -- end
            count = count + 1
        end
    end
    -- dump(self.exchangeList, "exchangeList after check+++")
    return true
end

function KingReturnDiscountView:cellSizeForTable (table, index)
    -- dump("KingReturnDiscountView:cellSizeForTable+++ "..index)
    return 640,160
end

function KingReturnDiscountView:onEnter ()
    registerScriptObserver(self, self.getDataBack, 'ToNewServerController:refreshFromData')
end

function KingReturnDiscountView:onExit ()
    unregisterScriptObserver(self, 'ToNewServerController:refreshFromData')
end

function KingReturnDiscountView:onBuyButtonClick ()
    -- dump("KingReturnDiscountView:onGetButtonClick() ~~~~~~~")
    self.ui.m_buyButton:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_exchangeId)
end

function KingReturnDiscountView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnDiscount"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnDiscountView:getDataBack ()
    -- dump(self.class, "KingReturnDiscountView:getDataBack()")
    self:processData()
end

function KingReturnDiscountView:refreshView ()
    -- dump(self.m_showData, "show data++",10)
    self.ui:setTableViewDataSource("m_listTableView", self.exchangeList)
    self:pushUpdateTipCountMsg()
end

return KingReturnDiscountView

