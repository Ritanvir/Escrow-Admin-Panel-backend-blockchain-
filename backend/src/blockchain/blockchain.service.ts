import { Injectable } from "@nestjs/common";
import { Contract, JsonRpcProvider, Wallet } from "ethers";
import * as escrowJson from "./abi/Escrow.json";
import * as tokenJson from "./abi/TestToken.json";

@Injectable()
export class BlockchainService {
  provider: JsonRpcProvider;
  adminWallet: Wallet;
  escrow: Contract;
  token: Contract;

  constructor() {
    const rpc = process.env.SEPOLIA_RPC_URL!;
    const pk = process.env.ADMIN_PRIVATE_KEY!;
    const escrowAddress = process.env.ESCROW_ADDRESS!;
    const tokenAddress = process.env.TOKEN_ADDRESS!;

    this.provider = new JsonRpcProvider(rpc);
    this.adminWallet = new Wallet(pk, this.provider);

    this.escrow = new Contract(escrowAddress, (escrowJson as any).abi, this.adminWallet);
    this.token = new Contract(tokenAddress, (tokenJson as any).abi, this.adminWallet);
  }
}
