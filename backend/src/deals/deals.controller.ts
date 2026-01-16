import { Body, Controller, Get, Param, Post } from "@nestjs/common";
import { DealsService } from "./deals.service";

@Controller("deals")
export class DealsController {
  constructor(private readonly deals: DealsService) {}

  @Post()
  create(@Body() dto: {
    dealIdOnChain: number;
    clientWallet: string;
    sellerWallet: string;
    token: string;
    amount: string;
    txCreate?: string;
  }) {
    return this.deals.create(dto);
  }

  @Get()
  list() {
    return this.deals.list();
  }

  @Get(":dealIdOnChain")
  getOne(@Param("dealIdOnChain") dealIdOnChain: string) {
    return this.deals.getByDealIdOnChain(Number(dealIdOnChain));
  }
}
